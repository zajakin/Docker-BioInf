#!/usr/bin/bash
  WD=`pwd`
  WD=`readlink -f $0`
  WD=`dirname $WD`
  [ `basename $WD` == "scripts" ] && WD=`dirname $WD`
  
  mount | grep ' on /home/' | sed 's/.* on //' | awk -F '/' '/\/home/ {print $4}' > $WD/mounted.lst && awk '!/^#/ {print $2}' $WD/staff.tsv > $WD/staff.lst && grep -vxf $WD/mounted.lst $WD/staff.lst | grep '[^[:space:]]' > $WD/mount.lst
  [ `stat -c%s $WD/mount.lst` != 0 ] && awk -F"\t" '!/^#/ {print $NF}' $WD/staff.tsv | grep '[^[:space:]]' | grep -f $WD/mount.lst | xargs -l1 bash -c 
  mount | grep ' on /home/' | sed 's/.* on //' | awk -F '/' '/\/home/ {print $4}' > $WD/mounted.lst
  echo "  Mounted" && grep -f $WD/mounted.lst $WD/staff.lst && echo "  Not mounted" && grep -v -f $WD/mounted.lst $WD/staff.lst
