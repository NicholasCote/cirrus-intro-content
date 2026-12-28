# CIRRUS workshop: start here

These pages teach Kubernetes, and then CIRRUS, NCAR's Kubernetes platform. They
come in two parts:

* **Part 1, Kubernetes in general** (pages 1–4): containers, Kubernetes objects,
  the `kubectl` commands you will use every day, and Helm. Nothing here is
  specific to CIRRUS. It runs the same on any cluster.
* **Part 2, CIRRUS** (pages 5–17): signing in, your namespace and the Capsule
  fence around it, Harbor, Argo CD, secrets, storage, CI, observability, and the
  specialised services.

So there are two places to run them.

| | a CIRRUS workshop session | a GitHub Codespace |
| --- | --- | --- |
| the cluster | CIRRUS (`mlc1`), the real platform | a single-node k3s, started with the Codespace |
| you need | a UCAR account | a GitHub account |
| sign-in | Entra ID, device code, about hourly | none |
| your namespace | `ood-<username>`, inside a Capsule tenant | `workshop`; you are the cluster's admin |
| Part 1 | yes | yes |
| Part 2 | yes | read it; most commands need CIRRUS |

**For Part 1 it does not matter which you use.** Every command on pages 1–4 runs
against either cluster unchanged: a Pod is a Pod. Where the answers differ (what
you are allowed to do, which image the demos run, how a request gets in from
outside) the page says so, and the difference is itself part of the lesson.

---

## Running in a CIRRUS workshop session

You are inside a container running on a Kubernetes cluster, with a terminal, an
editor, and the tools to talk to that cluster as *yourself*. Nothing here is a
simulation: the commands on these pages act on a real cluster, in a namespace
that belongs to you.

### Three things first

Do these before anything else. Each of the later pages assumes they worked.

#### 1. Open a terminal

* **JupyterLab** — *File → New → Terminal*, or the `+` launcher, then *Terminal*.
* **VS Code** — *Terminal → New Terminal*, or `Ctrl`+`` ` ``.

#### 2. Sign in to the cluster

Your first `kubectl` command triggers a sign-in. Run it in the terminal, not in
a notebook — the prompt has nowhere to appear inside a kernel and will simply
time out.

```bash
kubectl get pods
```

It prints something like:

```
To sign in, use a web browser to open the page https://microsoft.com/devicelogin
and enter the code XXXXXXXXX to authenticate.
```

Open that URL in a **new browser tab**, enter the code, and finish the sign-in
with your normal NCAR credentials. There is no browser inside this container,
which is why it hands you a code instead of opening one for you.

The command then completes. The token is cached for about an hour, so the next
`kubectl` will not ask again. When it expires you sign in once more — see
[Troubleshooting](99-troubleshooting.ipynb#i-am-asked-to-sign-in-again) for why
there is no silent refresh.

#### 3. Check the session

```bash
cirrus-check
```

Twenty checks: is there a session kubeconfig, is it pointed at the workshop
cluster and *your* namespace, is your home directory being kept out of harm's
way, can a token be obtained, does an authorized call come back. Every line
should say `PASS`. If any say `FAIL`, the message names what to fix — and
[Troubleshooting](99-troubleshooting.ipynb) covers the ones that come up.

---

## Running in a GitHub Codespace

This repository has a dev container that brings up a Kubernetes cluster for you,
so Part 1 can be done with nothing but a browser and a GitHub account.

1. On the repository's GitHub page: **Code → Codespaces → Create codespace on
   main**. (Or, with Docker and VS Code on your own machine, open the folder and
   choose **Reopen in Container**: it is the same dev container.)
2. Wait for it to finish setting up. The first start installs the tools and
   creates the cluster, which takes a few minutes; later starts only wake the
   cluster up. The *Creating Codespace* log shows `==> ready` when it is done.
3. In a terminal:

   ```bash
   kubectl get nodes          # one node, Ready
   kubectl config get-contexts  # k3d-workshop, namespace workshop
   ```

4. Open [page 1](01-containers.ipynb) and choose the Python kernel when asked.

What is in it, all pinned in `.devcontainer/`:

* **k3s** (via k3d, running in the Codespace's own Docker), on the same
  Kubernetes minor version as CIRRUS, with its Traefik ingress controller and
  metrics server.
* A **`workshop` namespace** with a ResourceQuota and a LimitRange, shaped like a
  CIRRUS namespace so that quota failures look the same.
* `kubectl`, `helm`, `stern`, `k3d`, `jq`, `yq`, Docker, and Python with
  `ipykernel`, `kubernetes` and `pyyaml`; `k` is aliased to `kubectl`, with
  completion.
* `$IMG` set to `python:3.12-slim`, preloaded onto the node, for the demos to run.

What it cannot stand in for: anything in Part 2. There is no Capsule, no Entra ID
sign-in, no Harbor, Argo CD or OpenBao, and nothing outside the Codespace can
reach an Ingress in it. (You can still try an Ingress on page 2, through a
port-forward to Traefik.) Services are reached with `kubectl port-forward`, which
VS Code will offer to open in your browser.

When something is off:

```bash
bash .devcontainer/start-cluster.sh     # start or repair the cluster; safe to re-run
k3d cluster delete workshop && bash .devcontainer/start-cluster.sh   # start over
```

Files the lessons write go in `work/` in the repository, which git ignores.

---

## The pages

Eighteen notebooks, in two parts, in the order the work actually happens. They
are yours to run and scribble in: in a CIRRUS session, once you have run one it
is kept across sessions rather than replaced from the image.

| | lesson | what it covers |
| --- | --- | --- |
| 0 | [Introduction](00-introduction.ipynb) | Why the platform looks the way it does: from your own server, to VMs, to containers, to Kubernetes, and why the code lives in git. No commands, and the place to start if Kubernetes is new to you |

### Part 1 — Kubernetes in general: any cluster, CIRRUS or the Codespace

| | lesson | what it covers |
| --- | --- | --- |
| 1 | [Containers](01-containers.ipynb) | What a container actually is, seen from inside one; images and layers; how to build one; registries, tags and digests |
| 2 | [Kubernetes](02-kubernetes.ipynb) | The control loop, the kubeconfig and namespaces; Pods, Deployments, Services, Ingresses, PVCs, labels, ConfigMaps and Secrets — written and applied by hand |
| 3 | [Working with kubectl](03-kubectl.ipynb) | `get`, `describe`, `events`, `explain`, `logs`, `exec`, `port-forward` and debug pods — then six failures caused on purpose, and how to name each one |
| 4 | [Helm](04-helm.ipynb) | Packaging those manifests into something installable, configurable and reviewable |

These build on each other: the application you deploy by hand on page 2 is the
one you package on page 4. If Kubernetes is new to you, this is the part to
spend time on, and the Codespace is a fine place to do it.

### Part 2 — CIRRUS

| | lesson | what it covers |
| --- | --- | --- |
| 5 | [Orientation](05-orientation.ipynb) | What CIRRUS is, the two sites, when to use it instead of Casper or Derecho, how to get access — including `kubectl` from your own machine — and what comes with it |
| 6 | [Your namespace on CIRRUS](06-cirrus-access.ipynb) | Signing in with Entra ID and `kubelogin`; Capsule tenants and the fence around your namespace; quota; and the CIRRUS shape of an Ingress, a storage class and a secret |
| 7 | [Harbor](07-harbor.ipynb) | The CIRRUS registry: projects, the CLI secret, robot accounts for CI, CVE scans and SBOMs |
| 8 | [Argo CD](08-argocd.ipynb) | GitOps: the cluster pulling its own desired state from a repository, how an application gets onboarded here, and optional progressive releases with Argo Rollouts |
| 9 | [Secret Manager](09-secrets.ipynb) | OpenBao: where credentials live, and how they reach a pod without ever touching git |
| 10 | [Storage](10-storage.ipynb) | PVCs and storage classes, a PostgreSQL database with CloudNativePG, GLADE, and the on-site S3 |
| 11 | [Automation](11-github-actions.ipynb) | GitHub Actions runners on cluster hardware, building images without a Docker daemon, CI security — and Argo Workflows for scheduled data pipelines |
| 12 | [Observability](12-observability.ipynb) | Finding your logs and metrics in Grafana, and alerting on your own application |

Pages 5 to 8 take the chart from Part 1 onto CIRRUS: who you are there, where
the image lives, and how git deploys it. Pages 9 to 12 carry on with the same
application, each adding the next thing a real service needs: credentials,
storage, automated builds, and monitoring. They are mostly prose, with few cells
to run, because the work is a web UI, a ticket, or a manifest you commit rather
than a command you type. Each still makes sense on its own when you come back to
it later.

### Then — the CIRRUS services you pick from

| | lesson | what it covers |
| --- | --- | --- |
| 13 | [Specialized workloads](13-workloads.ipynb) | A one-screen map of pages 14 to 17: which one fits your work |
| 14 | [Jupyter](14-jupyter.ipynb) | JupyterHub, GPUs, your own environments, Dask, and public Binder |
| 15 | [Functions](15-functions.ipynb) | Fission: a function at a URL with no chart, and the same thing under GitOps |
| 16 | [MPI](16-mpi.ipynb) | The MPI Operator, and when Derecho is the better answer |
| 17 | [LLM services](17-llm.ipynb) | The local LLM: chat, editors and coding agents, and using them safely |
| — | [Troubleshooting](99-troubleshooting.ipynb) | The failures people actually hit here |

Pages 13 to 17 are for work that is not a web service. They do not depend on
each other: page 13 says which one you need, and you can read just that one.
Troubleshooting is a lookup table.

Most pages from 1 to 12 end with **Where that leaves the workload**: what the
application can do now, what it still cannot, and which page fixes that. Read
those endings in a row and you have the whole workshop in miniature.

### Running them

In a CIRRUS session, sign in from a **terminal** first (`kubectl get pods`) and
complete the device-code prompt. A credential prompt cannot be shown inside a
kernel, so the first `kubectl` in a notebook will only time out. You will need
to do it again roughly hourly, when the token expires. In the Codespace there is
nothing to sign in to.

Then run the setup cell at the top, once — it sets the working directory and
`$IMG` in the kernel, which every `%%bash` cell inherits. A handful of steps are
terminal-only by nature — an interactive shell, watching two things at once —
and appear as plain code blocks rather than runnable cells.

If you would rather read a lesson than run it, `cirrus-intro 3` pages it in a
terminal in a CIRRUS session, and `jupyter nbconvert --to markdown
02-kubernetes.ipynb` writes it out as a Markdown file you can keep, anywhere.

---

## Where things live

This section is about a CIRRUS session. In the Codespace, the repository is at
`/workspaces/<repository>`, lessons write their files to `work/` inside it, and
everything under `/workspaces` survives a stop and restart; the rest of the
container is rebuilt from `.devcontainer/` when it is rebuilt.

| path | what it is | survives the session? |
| --- | --- | --- |
| `~/cirrus-intro/` | your working directory — the editor opens here | **yes**, it is on your GLADE home |
| `~/cirrus-intro/README.md` | this page | replaced from the image every launch |
| `~/cirrus-intro/` | the lessons | notebooks you have run are kept; untouched ones refresh every launch |
| `/tmp/cirrus/` | caches, tokens, editor state | no, it is the pod's own disk |
| `/opt/cirrus/` | the read-only bits the image ships | it is the image |

Two consequences worth internalising:

**Put your work in `~/cirrus-intro/`, not outside the lesson files.** This page is
replaced from the image at every launch — that is how you get corrections without
re-copying anything — so it is read-only, and your editor will refuse to save
over it rather than let you lose an edit. The lessons are the exception: once you
have run a notebook it is yours, and it is kept across launches instead of being
replaced. Any *other* file you leave in `cirrus-intro/` is gone next session.
Everything else in `~/cirrus-intro/` is yours and persists.

**Your home directory is shared with Casper and Derecho.** This session
deliberately writes almost nothing to it: caches, Python packages and editor
state all go to `/tmp/cirrus/` instead. A wheel built inside this container and
installed into `~/.local` can break your HPC logins outright — different glibc,
different CPU features. If you `pip install` something here, it lands in the
session, not in your home, and it is gone next launch. That is intentional.

---

## What is installed

```bash
cirrus-versions          # every pinned tool and its version
cirrus-versions --check  # re-run each one and diff against the pin
```

The short list: `kubectl`, `helm`, `argocd`, `stern`, `kubelogin`, `yq`, `jq`,
`git`, plus Python with `kubernetes` and `pyyaml`. Nothing is `latest` — a
session that worked at the last workshop works at the next one.

In the Codespace there is no `cirrus-versions`; `cat /opt/cirrus/versions.txt`
lists what `.devcontainer/` installed, and the pins themselves are in
`devcontainer.json`, `post-create.sh` and `start-cluster.sh`.

`kubectl`, `helm`, `argocd` and `stern` have tab completion in `bash` and `zsh`,
and `k` is an alias for `kubectl` with completion wired to it too:

```bash
k get po        # same as kubectl get pods
k get <TAB>     # completes resource types
```

`tcsh` gets the alias and the environment but no completion — those tools only
publish `bash` and `zsh` completions.

---

## Reading these pages

They are Markdown, and they are set up to open **rendered** rather than as
source in both editors.

* **JupyterLab** — this page opened on launch; links between pages open in a new
  tab. To see the raw Markdown: right-click the file in the browser → *Open With*
  → *Editor*.
* **VS Code** — this page opened as the folder's README; links between pages open
  in the same preview. To see the raw Markdown: right-click the file → *Open
  With…* → *Text Editor*.

From a terminal, in any editor:

```bash
cirrus-intro          # list the lessons
cirrus-intro 2        # read lesson 2 in the pager
```

(That reads the Markdown edition — a notebook is not much use in a pager.)

---

## Going further

These pages are an introduction: enough of each idea to use it, and enough
vocabulary to read the real documentation. When you want a full hands-on
workshop on one of them, these are the CIRRUS ones, and they fit together:

| workshop | what it adds |
| --- | --- |
| [nbviz-to-container](https://github.com/NicholasCote/nbviz-to-container) | takes a Jupyter notebook visualisation and turns it into a containerised web server — the natural sequel to [page 1](01-containers.ipynb), and the one to do first if containers are the new part |
| [k8s-argo-codespace](https://github.com/NicholasCote/k8s-argo-codespace) | Argo CD end to end against a real Flask application and Helm chart: install it, deploy through it, change a value in git and watch it sync, then break the image tag and watch it hold |
| [gitops-harbor-workshop](https://github.com/NicholasCote/gitops-harbor-workshop) | the CI half — GitHub Actions building an image, a Harbor robot account, pushing to `hub.k8s.ucar.edu`, and Argo CD picking it up |

Each runs in a GitHub Codespace with its own cluster, so you can work through
them without needing CIRRUS access.

And one repository that is not a workshop but is the thing you will actually copy
from: **[NCAR/cirrus-examples](https://github.com/NCAR/cirrus-examples)** — the
platform's own Helm charts for a web application, a service, Ceph and NFS
volumes, PostgreSQL, Dask, OpenBao secrets and Prometheus alerts. Every page from
9 onwards points at one of them.

---

## Getting help

* `cirrus-check` first, always. It turns "Kubernetes is broken" into a line
  naming what is wrong.
* [Troubleshooting](99-troubleshooting.ipynb) for the specific failures this
  environment produces.
* NCAR HPC documentation:
  <https://ncar-hpc-docs.readthedocs.io/en/latest/compute-systems/cirrus/>
* The CIRRUS site — status, applications, architecture, and the request forms:
  <https://cirrus.k8s.ucar.edu/>
* A ticket, for anything that needs the team: the *New Service Request* and
  *Report Issue* forms linked from that site, or <cirrus-admin@ucar.edu>.
* At a live workshop: ask. That is what the room is for.

Ready — [0. Introduction](00-introduction.ipynb), or straight to
[1. Containers](01-containers.ipynb) to start Part 1, or
[5. Orientation](05-orientation.ipynb) if you know Kubernetes and want CIRRUS.
