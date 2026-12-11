set -x
for file in `cat /ptmpd3/Xiaoxue.Wang/new_bulls.list`
do
  k1=`echo $file |awk -F"_" '{print $1}'|tr [a-z] [A-Z]`
  k2=`echo $file |awk -F"_" '{print $2}'|tr [a-z] [A-Z]`
  k3=`echo $file |awk -F"_" '{print $3}'|tr [a-z] [A-Z]`
  echo "NUMBER OF BULLETINS TO MAKE01xxx MEMBER=$file " `date` "DKPH" >>/ptmpd3/Xiaoxue.Wang/new_bull/fix/$file
  echo "INEW B=600000$k1, F=$k2, W=$k3" >>/ptmpd3/Xiaoxue.Wang/new_bull/fix/$file
done
