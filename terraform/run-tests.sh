#!/usr/bin/env bash
# Runs the workbook's verification tests (p.11) from your LAPTOP through the bastion
# and saves REAL output to evidence/. Expected results are acceptance criteria only;
# your report must contain your own execution results.
#
# Usage: ./run-tests.sh <test>
#   baseline   Test 01  App-A -> App-B ping BEFORE peering (expect no replies)
#   forward    Test 02  App-A -> App-B ping AFTER routes   (expect 0% loss)
#   reverse    Test 03  App-B -> App-A ping AFTER routes   (expect 0% loss)
#   ssh        Test 04  ssh ewb-app-b through the bastion
#   failure    Controlled failure: ping while App-B ICMP rule is removed (expect 100% loss)
#   recovery   Ping after the rule is restored            (expect 0% loss)
set -uo pipefail

EVID_DIR="$(cd "$(dirname "$0")/.." && pwd)/evidence"
mkdir -p "$EVID_DIR"
STAMP="$(date +%Y%m%d-%H%M%S)"

APP_A_IP=10.10.2.10
APP_B_IP=10.20.1.10

run_on() { # run_on <ssh-host> <outfile> <peer-ip>
  local host="$1" out="$2" peer="$3"
  {
    echo "### host: ${host}   test: ${TEST}   time: $(date -Is)"
    echo "\$ ssh ${host} 'hostname; hostname -I; ping -c 4 ${peer}'"
    ssh -o ConnectTimeout=10 "${host}" "hostname; hostname -I; ping -c 4 ${peer}"
    echo "exit status: $?"
  } 2>&1 | tee "${out}"
}

TEST="${1:-}"
case "${TEST}" in
  baseline)
    echo "Expect: 100% packet loss (no peering, no peer routes)."
    run_on ewb-app-a "${EVID_DIR}/01-baseline-${STAMP}.txt" "${APP_B_IP}" ;;
  forward)
    echo "Expect: 4 transmitted, 4 received, 0% packet loss."
    run_on ewb-app-a "${EVID_DIR}/02-forward-${STAMP}.txt" "${APP_B_IP}" ;;
  reverse)
    echo "Expect: 4 transmitted, 4 received, 0% packet loss. (Needs App-B SSH, so peering must be on.)"
    run_on ewb-app-b "${EVID_DIR}/03-reverse-${STAMP}.txt" "${APP_A_IP}" ;;
  ssh)
    echo "Expect: a shell on App-B reached via the bastion."
    {
      echo "### test: 04 private SSH   time: $(date -Is)"
      echo "\$ ssh ewb-app-b 'hostname; hostname -I'"
      ssh -o ConnectTimeout=10 ewb-app-b 'hostname; hostname -I'
    } 2>&1 | tee "${EVID_DIR}/04-ssh-app-b-${STAMP}.txt" ;;
  failure)
    echo "Expect: 100% packet loss (App-B ICMP echo rule removed; SSH rule kept)."
    run_on ewb-app-a "${EVID_DIR}/05-failure-${STAMP}.txt" "${APP_B_IP}" ;;
  recovery)
    echo "Expect: 0% packet loss again (rule restored)."
    run_on ewb-app-a "${EVID_DIR}/06-recovery-${STAMP}.txt" "${APP_B_IP}" ;;
  *)
    sed -n '2,14p' "$0"; exit 1 ;;
esac
