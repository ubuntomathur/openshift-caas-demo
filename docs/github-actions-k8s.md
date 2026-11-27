# GitHub Actions se Kubernetes test — ek-ek step

Is repo mein ek robot (GitHub Actions) hai jo **asli Kubernetes cluster
bana kar** is project ki app ko chala kar dekhta hai. Cluster GitHub ki
machine ke andar banta hai aur test ke baad khud mit jata hai — isliye
ise **kind** (Kubernetes IN Docker) kehte hain. Yeh sirf test ke liye
hai; asli production cluster GKE/OpenShift par banta hai.

## Ek-ek step mein kya hota hai

| Step | Kaam | Matlab |
|------|------|--------|
| 1 | Code checkout | Robot repo ka code apni machine par le aata hai |
| 2 | `helm lint` | Helm chart ki likhawat/galti pehle hi pakad lo |
| 3 | kind cluster | Ek chhota sa asli Kubernetes cluster banta hai (1–2 minute) |
| 4 | `helm install` | App us cluster mein lag jati hai — 2 pods chalte hain |
| 5 | `kubectl get pods` | Saboot: pods Running/Ready dikhte hain |

## OpenShift wali cheezein band karke test hota hai

Yeh chart OpenShift ke liye hai, isliye test mein 2 cheezein band ki jati hain:

- `route.enabled=false` — Route sirf OpenShift mein hota hai, aam Kubernetes mein nahi
- `persistence.enabled=false` — ODF/Ceph storage class test cluster mein nahi hota

Baaki sab — Deployment, Service, NetworkPolicy — bilkul asli jaise chalta hai.

## Ek asli seekh: image badli gayi hai (Run 1–2 fail hue the)

Pehli do runs isliye fail hue ki pods `ErrImagePull` mein atke rahe —
chart ki asal image `quay.io/openshift-examples/hello-openshift` ab
**public nahi rahi**, quay.io `401 Unauthorized` deta hai. Isliye test
mein sirf Actions ke andar image badal kar `nginx` (port 80) use hoti
hai. Chart ki asal setting waisi ki waisi hai. Fail ki wajah pakadne
ke liye workflow mein ek **debug step** hai — fail hote hi woh pods ki
haalat aur events dikha deta hai.

## Result kahan dekhe?

Repo ke **Actions** tab → **Kubernetes Test (kind)** run kholo:

- **Hara tick (✓)** = cluster bana, app chali, pods Ready
- **Laal cross (✗)** = jis step par ruka, wahi asli dikkat hai

Workflow file: `.github/workflows/k8s-test.yml`
