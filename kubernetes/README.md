# Distributed mode on Kubernetes

These manifests run `test.jmx` from one controller Job on two worker pods. The workers run as a StatefulSet behind a headless Service. Results and the HTML report are written to a PersistentVolumeClaim.

| File | What it creates |
|------|-----------------|
| `workers.yaml` | Headless Service `jmeter-workers` and StatefulSet `jmeter-worker` (2 replicas) |
| `controller-job.yaml` | Job `jmeter-controller`, which runs the test on `jmeter-worker-0` and `jmeter-worker-1` |
| `results-pvc.yaml` | PVC `jmeter-results` (1Gi) for `results.jtl` and `report/` |
| `kustomization.yaml` | ConfigMap `jmeter-test-plan` built from `test.jmx`, plus the image tag |
| `results-reader.yaml` | Temporary pod for copying results out (not applied by default) |

All pods run as UID 1000 with `runAsNonRoot: true`.

## Run

```bash
kubectl apply -k kubernetes/
kubectl wait --for=condition=complete job/jmeter-controller --timeout=10m
kubectl logs job/jmeter-controller
```

The controller retries the connection to the workers for up to 60 seconds, so you can apply everything at once.

## Get the HTML report

```bash
kubectl apply -f kubernetes/results-reader.yaml
kubectl wait --for=condition=Ready pod/jmeter-results-reader
kubectl cp jmeter-results-reader:/results ./results
kubectl delete pod jmeter-results-reader
```

Open `results/report/index.html`.

## Run again

JMeter writes the report into the same volume, so remove the previous run first:

```bash
kubectl delete -k kubernetes/
kubectl apply -k kubernetes/
```

## Customise

- **Test plan:** replace `test.jmx`. The kustomization turns it into a ConfigMap mounted at `/test`. To ship CSV files with the plan, add them to the `configMapGenerator` files list; they are mounted next to the plan under `/test`.
- **Load:** edit `-Gthreads`, `-Grampup` and `-Gloops` in `controller-job.yaml`. Threads are per worker.
- **Workers:** change `replicas` in `workers.yaml` and list every pod (`jmeter-worker-N.jmeter-workers`) in the controller's `-R` argument.
- **Image tag:** change `newTag` in `kustomization.yaml`, for example to `5.6.3`.
- **Resources:** each worker requests 250m CPU and 512Mi memory, with a 1Gi limit. Raise these for heavier tests.

RMI SSL is disabled because the traffic stays inside the cluster. The `jmeter-workers` NetworkPolicy only admits pods labelled `app: jmeter-controller` on ports 1099 and 50000; it is enforced only if your CNI supports NetworkPolicy (Calico, Cilium, kindnet in kind 0.24+).
