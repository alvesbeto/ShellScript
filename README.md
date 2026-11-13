# ShellScript
Collection of shell scripts

### Update and install applications for systems based on Ubuntu 20.04

via curl
```bash
bash -c "$(curl -fsSL https://cdn.jsdelivr.net/gh/alvesbeto/ShellScript@master/UbuntuBasedInstall.sh)"
```

via wget
```bash
bash -c "$(wget https://cdn.jsdelivr.net/gh/alvesbeto/ShellScript@master/UbuntuBasedInstall.sh -O -)"
```

### Antares — pre-built `.deb` (feature/runCommandAtLine)

Downloads and installs a pre-compiled Antares package from [Google Drive](https://drive.google.com/file/d/1BB1HUKe87K2NEY4UKjQrbLV2zwFw-ALh/view?usp=drive_link). Removes an existing `antares` package first. Requires `curl` (installed by the script). No nvm or local build.

via curl
```bash
bash -c "$(curl -fsSL https://cdn.jsdelivr.net/gh/alvesbeto/ShellScript@master/antares-feature-deb.sh)"
```

via wget
```bash
bash -c "$(wget https://cdn.jsdelivr.net/gh/alvesbeto/ShellScript@master/antares-feature-deb.sh -O -)"
```

### Install nvm and Node.js LTS

via curl
```bash
bash -c "$(curl -fsSL https://cdn.jsdelivr.net/gh/alvesbeto/ShellScript@master/nvm.sh)"
```

via wget
```bash
bash -c "$(wget https://cdn.jsdelivr.net/gh/alvesbeto/ShellScript@master/nvm.sh -O -)"
```

### Install and configure Docker

via curl
```bash
bash -c "$(curl -fsSL https://cdn.jsdelivr.net/gh/alvesbeto/ShellScript@master/docker.sh)"
```

via wget
```bash
bash -c "$(wget https://cdn.jsdelivr.net/gh/alvesbeto/ShellScript@master/docker.sh -O -)"
```

### Install and configure Cursor

via curl
```bash
bash -c "$(curl -fsSL https://cdn.jsdelivr.net/gh/alvesbeto/ShellScript@master/cursor.sh)"
```

via wget
```bash
bash -c "$(wget https://cdn.jsdelivr.net/gh/alvesbeto/ShellScript@master/cursor.sh -O -)"
```

### Install and configure ngrok
[Visit the ngrok site first to generate your token](https://dashboard.ngrok.com/login)

via curl
```bash
bash -c "$(curl -fsSL https://cdn.jsdelivr.net/gh/alvesbeto/ShellScript@master/ngrok.sh)"
```

via wget
```bash
bash -c "$(wget https://cdn.jsdelivr.net/gh/alvesbeto/ShellScript@master/ngrok.sh -O -)"
```
