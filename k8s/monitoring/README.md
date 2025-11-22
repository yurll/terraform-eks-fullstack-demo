For more details about ovsevability setup, please refer to my article on LinkedIn.

### Pre-requsites:
 - EKS installed
 - Certificate for Ingress in exists within the AMC, at required region
 - Domain name exists and configuted for the ALB

### Some considerations and improvements that were used here:
 - Highlights: grafana is behind the existing ingress
 - Ingress works within the ifferent namespaces
 - [Grafana is using subpath](https://grafana.com/docs/grafana/latest/setup-grafana/configure-grafana/)
 - Loki is configured to use EBS volumes (here we can improve [for S3](https://grafana.com/docs/loki/latest/operations/storage/#-supported-and-recommended-chunks-stores))

Assign the required variables, which can be taken from our previous EKS setup:
```bash
export DOMAIN_NAME=<domain-name>
export ACM_CERTIFICATE_ARN=<domain-name>
export EKS_CLUSTER_NAME=<cluster-name>
```

You have to verify that you have installed requiremens for your EBS controllers:
```bash
eksctl create iamserviceaccount \
  --name ebs-csi-controller-sa \
  --namespace kube-system \
  --cluster ${EKS_CLUSTER_NAME} \
  --attach-policy-arn arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy \
  --approve
```


Render all templates by substituting variables into new files:
```bash
for file in $(find k8s/monitoring/templates -name "*.yaml"); do
  envsubst < "$file" > "k8s/monitoring/${ENVIRONMENT}/$(basename "$file")"
done
```

Create a namespace and configure our StorageClass
```bash
kubectl create namespace monitoring
kubectl apply -f k8s/monitoring/storageclass.yaml
```

Now we can add requirer helm repos:
```bash
helm repo add grafana https://grafana.github.io/helm-charts
helm repo add vm https://victoriametrics.github.io/helm-charts/
```

Installing Victoria Metrics:
```bash
helm upgrade --install vmsingle vm/victoria-metrics-single \
  --namespace monitoring \
  --set server.persistentVolume.storageClassName=gp3 \
  --set server.persistentVolume.size=1Gi
```

Installing Loki:
```bash
helm upgrade --install loki grafana/loki --namespace monitoring -f k8s/monitoring/loki-values.yaml
```
And next, installing Promtail:
```bash
helm upgrade --install promtail grafana/promtail --namespace monitoring
```

Installing Grafana:
```bash
helm upgrade --install grafana grafana/grafana \
  --namespace monitoring \
  -f k8s/monitoring/grafana-values.yaml
```
Once we have grafana up and running we can add ingress for the grafana. We'll reuse the exising ALB, as we used for the Demo app, so we have to apply the changes. Key points are annotations, especially `alb.ingress.kubernetes.io/group.name` should be the same as for our application ingress. Despite they are in different namespaces they will work well. This will save us some money.
```bash
kubectl apply -f k8s/monitoring/ingress.yaml
```
and we almost ready to open our Grafana UI. The last things is that we have to get our admin password from the Secrets:
```bash
kubectl get secret --namespace monitoring grafana -o jsonpath="{.data.admin-password}" | base64 --decode ; echo
```

### UI configuration and Dashboards

Perfect! You now have the core observability stack running in your EKS cluster:

To get to your Grafana use the following link: https://<your-domain>/grafana/

#### Victoria metrics as a data source

In Grafana UI → Connections → Data Sources → Add data source

Select Prometheus (VictoriaMetrics is compatible)

URL: http://vmsingle-victoria-metrics-single-server.monitoring.svc.cluster.local:8428


#### Loki as a log data source

In Grafana UI → Connections → Data Sources → Add data source

Select Loki

URL: http://loki.monitoring.svc.cluster.local:3100/

### Some tests

We can spin up some test pods to fun out test logs:
```bash
kubectl run loggen1 --image=busybox --restart=Never -n default -- /bin/sh -c "while true; do echo \"$(date -Iseconds) test log from loggen1\"; sleep 2; done" &
kubectl run loggen2 --image=busybox --restart=Never -n monitoring -- /bin/sh -c "while true; do echo \"$(date -Iseconds) monitoring log from loggen2\"; sleep 3; done" &
```

Stop producing logs
```bash
kubectl delete pod loggen1 loggen2 -n default monitoring --ignore-not-found
```

### Recomended Grafana Dashboard:
Import Dashboards:
  - ID 22523: [Kubernetes Dashboard](https://grafana.com/grafana/dashboards/22523-eks-dashboard/)
