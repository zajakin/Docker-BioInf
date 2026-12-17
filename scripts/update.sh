#!/usr/bin/bash
  WD=`pwd`
  WD=`readlink -f $0`
  WD=`dirname $WD`
  [ `basename $WD` == "scripts" ] && WD=`dirname $WD`
  
  # wget --no-cache https://github.com/zajakin/Docker-BioInf/raw/master/Docker-BioInf-per-student.sh -O $WD/Docker-BioInf-per-student.sh
  [ ! -d $WD/scripts ] && mkdir $WD/scripts
  for f in Docker-BioInf-per-student.sh scripts/update.sh scripts/add_user.sh scripts/lastVisit.sh
  do
    wget --no-cache https://github.com/zajakin/Docker-BioInf/raw/master/$f -O $WD/$f
    chmod +x $WD/$f
  done
  # wget --no-cache https://github.com/zajakin/Docker-BioInf/raw/master/scripts/update.sh -O $WD/scripts/update.sh
  # wget --no-cache https://github.com/zajakin/Docker-BioInf/raw/master/scripts/add_user.sh -O $WD/scripts/add_user.sh
  # wget --no-cache https://github.com/zajakin/Docker-BioInf/raw/master/scripts/delete_user.sh -O $WD/scripts/delete_user.sh
  # chmod +x $WD/Docker-BioInf-per-student.sh $WD/scripts/update.sh $WD/scripts/add_user.sh $WD/scripts/delete_user.sh

  sudo certbot renew
  cat  $WD/staff.tsv $WD/users.tsv | awk '!/^#/ {print $2}' | xargs -i docker exec {} /usr/bin/supervisorctl -c /etc/supervisor/conf.d/supervisord.conf restart 6_nginx
  cat  $WD/staff.tsv $WD/users.tsv | awk '!/^#/ {print $2}' | xargs -i docker exec {} /usr/bin/supervisorctl -c /etc/supervisor/conf.d/supervisord.conf restart 5_sshd

  cat  $WD/staff.tsv $WD/users.tsv | awk '!/^#/ {print $2}' | xargs -i docker exec {} bash -c "(echo -n '{}    ' && /sbin/rstudio-server version)" | sort -k2
  [ -e /data/rstudio-server-latest-amd64.deb ] && rm /data/rstudio-server-latest-amd64.deb
  wget -nv https://www.rstudio.org/download/latest/stable/server/jammy/rstudio-server-latest-amd64.deb -O /data/rstudio-server-latest-amd64.deb
  cat  $WD/staff.tsv $WD/users.tsv | awk '!/^#/ {print $2}' | xargs -i docker exec {} bash -c "(echo -n '{}    ' && /sbin/rstudio-server version)" | awk '!/2026.10/ {print $1}' | xargs -i docker exec {} env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends /data/rstudio-server-latest-amd64.deb

  # cat  $WD/staff.tsv $WD/users.tsv | awk '!/^#/ {print $2}' | xargs -i docker exec {} bash -c "(echo -n '{}    ' && LC_ALL=C.UTF-8 QT_QPA_PLATFORM=offscreen /usr/bin/ChromaZ --version --quit)" | sort -k2
  [ -e /data/ChromaZ_Linux_Install_amd64.deb ] && rm /data/ChromaZ_Linux_Install_amd64.deb
  wget -nv https://github.com/zajakin/ChromaZ/releases/latest/download/ChromaZ_Linux_Install_amd64.deb -O /data/ChromaZ_Linux_Install_amd64.deb
  cat  $WD/staff.tsv $WD/users.tsv | awk '!/^#/ {print $2}' | xargs -i docker exec {} env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends /data/ChromaZ_Linux_Install_amd64.deb

  # cat  $WD/staff.tsv $WD/users.tsv | awk '!/^#/ {print $2}' | xargs -i docker exec {} bash -c "(echo -n '{}    ' && /usr/bin/liftoverz --version)" | sort -k2
  [ -e /data/LiftOverZ-linux-installation.deb ] && rm /data/LiftOverZ-linux-installation.deb
  wget -nv https://github.com/zajakin/LiftOverZ/releases/latest/download/LiftOverZ-linux-installation.deb -O /data/LiftOverZ-linux-installation.deb
  cat  $WD/staff.tsv $WD/users.tsv | awk '!/^#/ {print $2}' | xargs -i docker exec {} env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends /data/LiftOverZ-linux-installation.deb
  
  cat  $WD/staff.tsv $WD/users.tsv | awk '!/^#/ {print $2}' | xargs -i docker exec {}  bash -c "echo -n '{}    ' && /usr/bin/supervisorctl -c /etc/supervisor/conf.d/supervisord.conf start 7_update"
  
  sudo apt update
  sudo apt upgrade -y --no-install-recommends
  sudo apt dist-upgrade -y --no-install-recommends
  sudo apt autoremove -y
  sudo apt autoclean -y

  
  