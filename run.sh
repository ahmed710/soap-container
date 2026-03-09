#!/bin/sh

# ==============================
# ENVIRONMENT CONFIG
# ==============================

ENV=${ENV:-DEV}

if [ -z "$BASE_URL" ]; then
  if [ "$ENV" = "DEV" ]; then
    BASE_URL="https://localhost:7244"
  elif [ "$ENV" = "QA" ]; then
    BASE_URL="https://localhost:7244"
  elif [ "$ENV" = "PROD" ]; then
    BASE_URL="https://localhost:7244"
  fi
fi

echo "Running in $ENV environment"
echo "Base URL = $BASE_URL"

# ==============================
# PATH CONFIG
# ==============================

BASE_DIR=$(cd "$(dirname "$0")" && pwd)
SOAPUI_BIN="/opt/soapui/bin"

AUTH_SUITE="Authentication"
LOGIN_CASE="Login"

# ==============================
# TIMESTAMP + REPORTS
# ==============================

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

REPORTS_DIR="$BASE_DIR/reports_$TIMESTAMP"
LOG_FILE="$REPORTS_DIR/soapui.log"
ERROR_FILE="$REPORTS_DIR/errors.txt"

mkdir -p "$REPORTS_DIR"

if [ ! -d "$SOAPUI_BIN" ]; then
  echo "ERROR: SoapUI bin not found."
  exit 1
fi

cd "$SOAPUI_BIN"

# ==============================
# EXECUTION LOOP
# ==============================

for PROJECT_XML in "$BASE_DIR"/*-soapui-project.xml; do

  PROJECT_NAME=$(basename "$PROJECT_XML")

  echo ""
  echo "================================================="
  echo "Running project: $PROJECT_NAME"
  echo "================================================="

  echo "Running LOGIN test case..."

  ./testrunner.sh \
    -r -j \
    -f "$REPORTS_DIR" \
    -PBASE_URL="$BASE_URL" \
    -s "$AUTH_SUITE" \
    -c "$LOGIN_CASE" \
    "$PROJECT_XML" >> "$LOG_FILE" 2>&1

  LOGIN_RESULT=$?
  echo "Login Exit Code = $LOGIN_RESULT"

  if [ "$LOGIN_RESULT" -ne 0 ]; then
    echo "LOGIN FAILED in $PROJECT_NAME" >> "$ERROR_FILE"
    echo "Stopping execution."
    exit "$LOGIN_RESULT"
  fi

  echo "Running FULL test suite..."

  ./testrunner.sh \
    -r -j \
    -f "$REPORTS_DIR" \
    -PBASE_URL="$BASE_URL" \
    "$PROJECT_XML" >> "$LOG_FILE" 2>&1

  RESULT=$?
  echo "Exit Code = $RESULT"

  if [ "$RESULT" -ne 0 ]; then
    echo "Project $PROJECT_NAME FAILED" >> "$ERROR_FILE"
    echo "Stopping execution."
    exit "$RESULT"
  fi

done

# ==============================
# ERROR SCAN
# ==============================

grep -iE "ERROR|FAILED|EXCEPTION" "$LOG_FILE" >> "$ERROR_FILE" 2>/dev/null

echo ""
echo "================================="
echo "EXECUTION FINISHED"
echo "Reports: $REPORTS_DIR"
echo "================================="

exit 0
