# ForgeOS: Personal Fedora Silverblue Workstation

A custom, immutable workstation image built on **Fedora Silverblue** using `bootc`, automated via GitHub Actions,
and extended with user-space Homebrew. This image is optimized for Intel based machines but its quite simple to adopt
for Nvidia or AMD. [RPM Fusion](https://rpmfusion.org/) is already included.

Credits to [Universal Blue](https://github.com/ublue-os) for ideas and inspiration.

---

## 🚀 First-Time Setup & Installation

To switch your machine to your personal GitHub-built image, simply point your deployment target directly to the public
registry.

### 1. Install the signature trust policy

Install the policy and public key before the first switch so that the ForgeOS
image is verified during the initial pull:

```bash
sudo install -D -m 0644 system_files/etc/containers/policy.json \
  /etc/containers/policy.json
sudo install -D -m 0644 system_files/etc/containers/registries.d/forgeos.yaml \
  /etc/containers/registries.d/forgeos.yaml
sudo install -D -m 0644 system_files/etc/pki/containers/forgeos.pub \
  /etc/pki/containers/forgeos.pub
```

This verifies ForgeOS images while retaining the host's normal ability to pull
other container images. Once rebased, the image manages these files.

### 2. Rebase onto ForgeOS

```bash
# Switch your immutable system to your custom image (no login required for public repos)
sudo bootc switch ghcr.io/robertlonnqvist/forgeos:latest

# Reboot to apply the changes
systemctl reboot
```

### 3. Post-Installation: Set Up Homebrew

Because this system is immutable, CLI utilities and developer tools are best managed in user-space via **Homebrew**.
All required compilation tools (`gcc`, `make`, `glibc-devel`) are pre-baked into your ForgeOS image layer so the
installation script will succeed smoothly.

Follow the official installation guide at [brew.sh](https://brew.sh)

Add LUKS discard support

```bash
rpm-ostree kargs --append="rd.luks.options=discard"
```

---

## 🛠️ Development and Update Workflow

The operating system configuration is stored in Git. Packages are installed
from the `Containerfile` and `build_files/install.sh`, while system
configuration files live under `system_files/`.

### Making Changes to Your OS

1. Modify the `Containerfile`, update `build_files/install.sh`, or add
   configuration under `system_files/`.
2. Verify that the image builds from the latest Fedora 45 base:

   ```bash
   podman build --pull=always -t forgeos:local -f Containerfile .
   ```

   The build runs `bootc container lint` as its final validation step.
3. Commit and push the changes:

   ```bash
   git add .
   git commit -m "chore: optimize configuration and layer packages"
   git push origin main
   ```

4. GitHub Actions builds the image for the default branch, pushes it to GHCR,
   and signs its digest with Cosign. Pull requests are built for validation but
   are not pushed or signed.

The build workflow also runs daily, using `--pull=always` to rebuild ForgeOS
from the newest available Fedora 45 base image.

---

### Pulling System Updates

When GitHub finishes building a new version—or when Fedora pushes regular security updates to its base image—apply
the changes on your physical machine:

```bash
# Pull and stage the latest system build
sudo bootc upgrade

# Reboot into your freshly updated system
systemctl reboot
```

---

## 🔄 Tracking System Changes

To inspect package upgrades, added system utilities, or upstream Fedora changes before or after you reboot, query the
local database diff log:

```bash
rpm-ostree db diff --changelogs
```
