# YAML Guide — Har File Kya Karti Hai

Project ki har YAML file ka kaam, aasan bhasha mein. (Guide in simple
Hinglish, because that is how the author explains it in interviews.)

## Helm chart — `helm/sample-app/`

Helm = Kubernetes/OpenShift ke liye "app ka packet". Ek chart mein poori
app band ho jati hai, aur ek command se install ho jati hai.

### `Chart.yaml` — chart ki pehchan-patra (ID card)
Chart ka naam (`sample-app`), version aur description. Koi kaam nahi karta,
bas batata hai ki yeh packet kiska hai aur kaun sa version hai.

### `values.yaml` — saari settings ek jagah
App ki woh saari values jo badli ja sakti hain: kitne pods chalenge
(`replicaCount: 2`), kaun si image, kaun sa port (8080), kitni CPU/memory,
storage kitna (1Gi) aur kaun si storage class (ODF). Code chhede bina
settings badalni ho to bas yeh file badlo.

### `templates/deployment.yaml` — app ko chalane wala
Yeh asal kaam ki file hai. Cluster ko kehti hai: is image ke **2 pods**
chalao, har pod ko itni CPU/memory do, aur data ke liye storage mount karo.
Pod gir jaye to Deployment khud naya pod utha deta hai.

### `templates/service.yaml` — andar ka raasta (internal address)
Pods aate-jaate rehte hain, unke address badalte rehte hain. Service ek
**sthai (fixed) naam/address** deti hai, taaki cluster ke andar koi bhi
hissa app ko hamesha ek hi jagah dhoondh sake.

### `templates/route.yaml` — bahar ka darwaza (public URL)
Service sirf cluster ke andar kaam karti hai. Route usi app ko **bahar ki
duniya ke liye https link** deti hai (edge TLS ke saath, yani surakshit
connection). User browser mein yahi link kholta hai.

### `templates/pvc.yaml` — storage ki maang
App ko data rakhne ke liye jagah chahiye. PVC cluster se kehti hai: mujhe
**1Gi storage do, ODF (Ceph) wali class se**. Asli disk ODF deta hai — pod
band ho ya doosri machine par chale jaye, data PVC mein mehfooz rehta hai.

### `templates/networkpolicy.yaml` — security guard
Yeh tay karti hai ki app ke pods tak **kaun pahuch sakta hai**. Is demo
mein sirf port 8080 par traffic allowed hai — baaki saare raaste band.
Galat ya anjaan traffic andar nahi ja sakta.

## GitOps — `gitops/application.yaml`

### ArgoCD ki hidayat (instruction)
ArgoCD ko kehti hai: **is GitHub repo ke `helm/sample-app` folder par nazar
rakho**. Wahan jo state hai, wahi cluster mein honi chahiye. Fark dikhe to
khud theek karo (`prune` = fazool cheezein hatao, `selfHeal` = haath se
hua badlav wapas purana kar do, `CreateNamespace` = jagah khud bana lo).
Yahi file pure GitOps chakkar ko chalati hai.

## CI/CD — `tekton/pipeline.yaml`

### Factory ki line (assembly line)
Code se live app tak ke teen steps ek line mein:

1. **clone** — GitHub se code uthao
2. **build** (buildah) — us code ki container image banao aur cluster ki
   registry mein rakho
3. **deploy** — app ko restart karo taaki nayi image chal pade, aur rollout
   pura hone tak ruko

## Storage check — `storage/odf-pvc-check.yaml`

### Test wali file
Yeh asal app ka hissa nahi hai — yeh **jaanch (smoke test)** hai. Ek chhota
sa 1Gi PVC banakar dekhti hai ki cluster mein ODF/Ceph storage sahi kaam
kar raha hai ya nahi. Storage mile to samjho ODF theek hai; PVC "Pending"
rahe to storage mein gadbad hai.

## Ek nazar mein

| File | Ek line mein |
|---|---|
| `Chart.yaml` | Chart ki ID card |
| `values.yaml` | Saari settings ek jagah |
| `deployment.yaml` | App ke pods chalata hai |
| `service.yaml` | Cluster ke andar ka fixed address |
| `route.yaml` | Bahar ke liye https link |
| `pvc.yaml` | ODF se storage ki maang |
| `networkpolicy.yaml` | Kaun andar aa sakta hai — security |
| `gitops/application.yaml` | ArgoCD ko Git par nazar rakhne ki hidayat |
| `tekton/pipeline.yaml` | Code → image → deploy ki factory line |
| `storage/odf-pvc-check.yaml` | ODF storage ki jaanch |
