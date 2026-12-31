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

The trust policy is needed before the initial switch; once rebased, it is managed by the ForgeOS image.
From a checkout of this repository:

```bash
sudo install -D -m 0644 system_files/etc/containers/policy.json \
  /etc/containers/policy.json
sudo install -D -m 0644 system_files/etc/containers/registries.d/forgeos.yaml \
  /etc/containers/registries.d/forgeos.yaml
sudo install -D -m 0644 system_files/etc/pki/containers/forgeos.pub \
  /etc/pki/containers/forgeos.pub
```

This policy rejects unsigned images by default and accepts signed ForgeOS images from
`ghcr.io/robertlonnqvist/forgeos`.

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

## 🛠️ Development & Update Workflow

Your operating system configuration is entirely cloud-native. Package layers and system-level configuration files
are managed strictly via Git.

### Making Changes to Your OS

1. Modify the `Containerfile` or drop configuration files into `system_files/` (e.g., adding keys to `/etc`).
2. Test your changes locally in the sandbox environment (see [Local Testing & Sandbox Environment](#-local-testing--sandbox-environment)).
3. Verify your production OS image build:
   ```bash
   podman build -t forgeos:local -f Containerfile .
   ```
4. Commit and push your changes to GitHub:
   ```bash
   git add .
   git commit -m "chore: optimize configuration and layer packages"
   git push origin main
   ```
5. GitHub Actions will automatically validate (`bootc container lint`), build, and publish your new image layer.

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
