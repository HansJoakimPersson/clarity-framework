#!/usr/bin/env sh
# Advisory routing only. Inputs are assessed facts, not authorization or runtime probes.
set -eu
[ "$#" -eq 6 ] || { printf '%s\n' 'usage: select-workflow.sh simple|multi-step auto|direct|planned|orchestrated|persistent ready|unavailable ready|unavailable optional|required allowed|blocked' >&2; exit 2; }
case "$1" in simple) baseline=direct ;; multi-step) baseline=planned ;; *) exit 2 ;; esac
case "$2" in auto|direct|planned|orchestrated|persistent) ;; *) exit 2 ;; esac
case "$3:$4" in ready:ready|ready:unavailable|unavailable:ready|unavailable:unavailable) ;; *) exit 2 ;; esac
case "$5" in optional|required) ;; *) exit 2 ;; esac
case "$6" in allowed) ;; blocked) printf '%s\n' 'decision=BLOCKED reason=operation-control'; exit 20 ;; *) exit 2 ;; esac
selected=$2
[ "$selected" != auto ] || selected=$baseline
case "$selected" in
  direct|planned) ;;
  orchestrated) [ "$3" = ready ] || selected=unavailable ;;
  persistent) [ "$3" = ready ] && [ "$4" = ready ] || selected=unavailable ;;
esac
if [ "$selected" = unavailable ]; then
  if [ "$5" = required ]; then
    printf '%s\n' 'decision=BLOCKED reason=required-mode-unavailable'
    exit 20
  fi
  printf 'decision=SELECT mode=%s reason=optional-mode-unavailable\n' "$baseline"
else
  printf 'decision=SELECT mode=%s reason=selected\n' "$selected"
fi
