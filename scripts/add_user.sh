#!/usr/bin/bash
  nuser=$1
  echo $nuser
  WD=`pwd`
  WD=`readlink -f $0`
  WD=`dirname $WD`
  SD=$WD
  [ `basename $WD` == "scripts" ] && WD=`dirname $WD`
  
  wget --no-cache https://github.com/zajakin/Docker-BioInf/raw/master/Docker-BioInf-per-student.sh -O $WD/Docker-BioInf-per-student.sh
  chmod +x $WD/Docker-BioInf-per-student.sh
  docker pull ghcr.io/zajakin/docker-bioinf
  cd $WD
  [[ "$nuser" == "" ]] && grep -h -v "^#" staff.tsv | grep '[^[:space:]]' | uniq | tr '\t' ' ' | sudo xargs -l -P 1 $WD/Docker-BioInf-per-student.sh
  [[ "$nuser" != "" ]] && awk -F"\t" "/\t$nuser\t/ {print}" staff.tsv | tr '\t' ' ' | sudo xargs -l -P 10 $WD/Docker-BioInf-per-student.sh
  $SD/remount_all.sh
  [ -e $WD/sync_admin.sh ] && $WD/sync_admin.sh
