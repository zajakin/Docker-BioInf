#!/usr/bin/bash
  WD=`pwd`
  WD=`readlink -f $0`
  WD=`dirname $WD`
  [ `basename $WD` == "scripts" ] && WD=`dirname $WD`
  
  [ ! -d $WD/scripts ] && mkdir $WD/scripts
  for f in Docker-BioInf.sh Docker-BioInf-per-student.sh \
           scripts/update.sh scripts/add_user.sh scripts/disk_usage.sh scripts/docker_images_versions.sh scripts/recreate_docker_image.sh \
           scripts/remount_all.sh scripts/remove_not_used_docker_images.sh scripts/lastVisit.sh scripts/delete_user.sh
  do
    wget --no-cache https://github.com/zajakin/Docker-BioInf/raw/master/$f -O $WD/$f
    chmod +x $WD/$f
  done

  sudo certbot renew
  cat  $WD/staff.tsv $WD/users.tsv | grep '[^[:space:]]' | awk '!/^#/ {print $2}' | xargs -i docker exec {} /usr/bin/supervisorctl -c /etc/supervisor/conf.d/supervisord.conf restart 6_nginx
  cat  $WD/staff.tsv $WD/users.tsv | grep '[^[:space:]]' | awk '!/^#/ {print $2}' | xargs -i docker exec {} /usr/bin/supervisorctl -c /etc/supervisor/conf.d/supervisord.conf restart 5_sshd

  # cat  $WD/staff.tsv $WD/users.tsv | awk '!/^#/ {print $2}' | xargs -i docker exec {} bash -c "(echo -n '{}    ' && /sbin/rstudio-server version)" | sort -k2
  VERSION=$(curl -ILs -o /dev/null -w '%{url_effective}' https://www.rstudio.org/download/latest/stable/server/jammy/rstudio-server-latest-amd64.deb | sed -E 's|.*/rstudio-server-||; s|-amd64\.deb$||')
  echo "RStudio $VERSION"
  [[ -n "$VERSION" ]] && [[ ! -e /data/rstudio-server-latest-amd64.txt || "$(< /data/rstudio-server-latest-amd64.txt)" != "$VERSION" ]] && rm -f /data/rstudio-server-latest-amd64.deb
  [ ! -e /data/rstudio-server-latest-amd64.deb ] && wget -nv https://www.rstudio.org/download/latest/stable/server/jammy/rstudio-server-latest-amd64.deb -O /data/rstudio-server-latest-amd64.deb && echo $VERSION > /data/rstudio-server-latest-amd64.txt
  cat  $WD/staff.tsv $WD/users.tsv | grep '[^[:space:]]' | awk '!/^#/ {print $2}' | xargs -i docker exec {} env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends /data/rstudio-server-latest-amd64.deb

  # cat  staff.tsv users.tsv | awk '!/^#/ {print $2}' | xargs -i docker exec {} bash -c "(echo -n '{}    ' && LC_ALL=C.UTF-8 QT_QPA_PLATFORM=offscreen /usr/bin/ChromaZ --version --quit)" | sort -k2
  VERSION=$(curl -Ls -o /dev/null -w '%{url_effective}' https://github.com/zajakin/ChromaZ/releases/latest | sed 's|.*/||')
  echo "ChromaZ $VERSION"
  [[ -n "$VERSION" ]] && [[ ! -e /data/ChromaZ_Linux_Install_amd64.txt || "$(< /data/ChromaZ_Linux_Install_amd64.txt)" != "$VERSION" ]] && rm -f /data/ChromaZ_Linux_Install_amd64.deb
  [ ! -e /data/ChromaZ_Linux_Install_amd64.deb ] && wget -nv https://github.com/zajakin/ChromaZ/releases/latest/download/ChromaZ_Linux_Install_amd64.deb -O /data/ChromaZ_Linux_Install_amd64.deb && echo $VERSION > /data/ChromaZ_Linux_Install_amd64.txt
  cat  $WD/staff.tsv $WD/users.tsv | grep '[^[:space:]]' | awk '!/^#/ {print $2}' | xargs -i docker exec {} env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends /data/ChromaZ_Linux_Install_amd64.deb

  # cat  staff.tsv users.tsv | awk '!/^#/ {print $2}' | xargs -i docker exec {} bash -c "(echo -n '{}    ' && /usr/bin/liftoverz --version)" | sort -k2
  VERSION=$(curl -Ls -o /dev/null -w '%{url_effective}' https://github.com/zajakin/LiftOverZ/releases/latest | sed 's|.*/||')
  echo "LiftOverZ $VERSION"
  [[ -n "$VERSION" ]] && [[ ! -e /data/LiftOverZ-linux-installation.txt || "$(< /data/LiftOverZ-linux-installation.txt)" != "$VERSION" ]] && rm -f /data/LiftOverZ-linux-installation.deb
  [ ! -e /data/LiftOverZ-linux-installation.deb ] && wget -nv https://github.com/zajakin/LiftOverZ/releases/latest/download/LiftOverZ-linux-installation.deb -O /data/LiftOverZ-linux-installation.deb && echo $VERSION > /data/LiftOverZ-linux-installation.txt
  cat  $WD/staff.tsv $WD/users.tsv | grep '[^[:space:]]' | awk '!/^#/ {print $2}' | xargs -i docker exec {} env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends /data/LiftOverZ-linux-installation.deb
  
  cat  $WD/staff.tsv $WD/users.tsv | grep '[^[:space:]]' | awk '!/^#/ {print $2}' | xargs -i docker exec {}  bash -c "echo -n '{}    ' && /usr/bin/supervisorctl -c /etc/supervisor/conf.d/supervisord.conf start 7_update"
  [ -e $WD/sync_admin.sh ] && $WD/sync_admin.sh

  sudo apt update
  sudo apt upgrade -y --no-install-recommends
  sudo apt dist-upgrade -y --no-install-recommends
  sudo apt autoremove -y
  sudo apt autoclean -y
