#!/usr/bin/bash
  WD=`pwd`
  WD=`readlink -f $0`
  WD=`dirname $WD`
  [ `basename $WD` == "scripts" ] && WD=`dirname $WD`
  
  mount | awk -F '/' '/\/home/ {print $4}' > $WD/mounted.lst && awk '!/^#/ {print $2}' $WD/staff.tsv > $WD/staff.lst && grep -vxf $WD/mounted.lst $WD/staff.lst > $WD/mount.lst
  awk -F"\t" '!/^#/ {print $NF}' $WD/staff.tsv | grep -f $WD/mount.lst | xargs -l1 bash -c 
  echo "  Mounted" && grep -f $WD/mounted.lst $WD/staff.lst && echo "  Not mounted" && grep -v -f $WD/mounted.lst $WD/staff.lst
