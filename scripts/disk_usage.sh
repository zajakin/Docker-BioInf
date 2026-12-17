#!/usr/bin/bash
  WD=`pwd`
  WD=`readlink -f $0` # bash -e ./disk_usage.sh
  WD=`dirname $WD`
  [ `basename $WD` == "scripts" ] && WD=`dirname $WD`
  echo $WD
  exit
  df -h | grep ^/dev/ | tee $WD/disk_usage.txt
  sudo repquota -as | awk '!($3~/K$/) && (NR>5) {print $3 "\t" $1}' | sort -hr | tee -a $WD/disk_usage.txt
  docker images | tee -a $WD/disk_usage.txt
  echo "
  
  Used inside Docker images:" | tee -a $WD/disk_usage.txt
  docker ps -a --format '{{.Size}}  {{.Names}}' | sort -hr | tee -a $WD/disk_usage.txt
