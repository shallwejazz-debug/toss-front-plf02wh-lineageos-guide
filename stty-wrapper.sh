#!/system/bin/sh
# toybox 0.8.3 stty "raw" turns ON iuclc/icrnl/ixon; turn them off again after a raw call.
/system/bin/toybox stty "$@"
rc=$?
dev=""; prev=""
for a in "$@"; do [ "$prev" = "-F" ] && dev="$a"; prev="$a"; done
case " $* " in
  *" raw "*)
    if [ -n "$dev" ]; then /system/bin/toybox stty -F "$dev" -iuclc -icrnl -ixon -ixoff -istrip -inlcr -igncr
    else /system/bin/toybox stty -iuclc -icrnl -ixon -ixoff -istrip -inlcr -igncr; fi ;;
esac
exit $rc
