#!/usr/bin/bash
  function help() {
  	printf "Usage: \n%s [-t to_user] <user name>\n%s [-b backup_folder] <user name>\n" $0 $0
  	exit 2
  }
  while getopts ":b:t:" opt; do
    case $opt in
      b) BD="$OPTARG"
      ;;
      t) to="$OPTARG"
      ;;
      h | ? | *) help
      ;;
    esac
  done
  shift $((OPTIND-1))
  nuser="$1"
  
  WD=`pwd`
  WD=`readlink -f $0`
  WD=`dirname $WD`
  SD=$WD
  [ `basename $WD` == "scripts" ] && WD=`dirname $WD`

  [ "$nuser" = "" ] && help
  [ ` awk '!/^#/ {print $2}' $WD/staff.tsv | grep '[^[:space:]]' | grep -cw $nuser` != 1 ] && echo "User $nuser not exists" && help

  [ "$BD" != "" ] && [ "$to" != "" ] && echo "-b and -t can't be used simultaneously" && help
  [ "$to" != "" ] && [ ` awk '!/^#/ {print $2}' $WD/staff.tsv | grep '[^[:space:]]' | grep -cw $to` != 1 ] && echo "User $to not exists" && help
  [ "$BD" != "" ] && [ ! -d "$BD" ] && echo "Folder $BD not exists" && help
  
	OUT="$WD/deleted_users/$nuser"
	[ ! -d "$WD/deleted_users" ] && mkdir -p "$WD/deleted_users"
  [ "$BD" != "" ] && OUT="$BD/$nuser"
  [ "$to" != "" ] && OUT="/home/$to/$to/$nuser"
  OOUT=$OUT
  i=1
  [ -d "$OUT" ] && while [ -d $OUT ]
  do
    OUT="$OOUT.$i"
    i=`echo "$i+1" | bc`
  done

	echo "User $nuser will be deleted and data moved to $OUT (WD=$WD BD=$BD to=$to OUT=$OUT) "
	
  docker exec $nuser bash -c "apt-mark showmanual | grep -vFf /image_packages.txt > /etc/supervisor/conf.d/installed_packages.txt"
  docker stop $nuser
  pid=` docker inspect -f '{{.State.Pid}}' $nuser`
  [ "$pid" != "" ] && [ "$pid" != 0 ] && sudo kill -9 $pid
  pid=` sudo ps aux | grep containerd-shim | grep $(docker inspect -f '{{.Id}}' $nuser) | awk '{print $2}'`
  [ "$pid" != "" ] && [ "$pid" != 0 ] && sudo kill -9 $pid
  docker stop $nuser
  docker rm $nuser
  
	for f in ` mount | grep " on /home/$nuser/$nuser/" | sed 's/.* on //'  | sed 's/ .*/ /'`
	do
	  sudo -u $nuser fusermount -qu $f
	  [ `mount | grep -c $f` = 1 ] && sudo -u $nuser fusermount -qzu $f
	  [ `mount | grep -c $f` = 1 ] && sudo umount -f $f 
	done
  sudo mv /home/$nuser/$nuser $OUT
  [ "$to" != "" ] && sudo chown -R ${to}:docker $OUT
  docker volume rm $nuser
  sudo userdel --remove $nuser
  
  [ -e $WD/sync_admin.sh ] && $WD/sync_admin.sh
