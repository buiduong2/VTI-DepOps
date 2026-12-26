
#!/usr/bin/env bash

set -euo pipefail

SERVICE_ACCOUNT="jenkins-deployer"
TOKEN_SECRET="jenkins-deployer-token"

usage() {
    echo "Usage:"
    echo "  $0 <source-context> <namespace> <target-context> <output-file> [api-server-override]"
}

if [[ $# -lt 4 || $# -gt 5 ]]; then
    usage
    exit 1
fi

SOURCE_CONTEXT="$1"
NAMESPACE="$2"
TARGET_CONTEXT="$3"
OUTPUT_FILE="$4"
API_SERVER_OVERRIDE="${5:-}"

# Validate required tools
for command in kubectl base64 mktemp; do
    if ! command -v "$command" >/dev/null 2>&1; then
        echo "ERROR: Required command not found: $command" >&2
        exit 1
    fi
done

umask 077

echo "=== Jenkins Kubeconfig Generation ==="
echo "Source context: $SOURCE_CONTEXT"
echo "Namespace: $NAMESPACE"
echo "Target context: $TARGET_CONTEXT"

# Verify existing ServiceAccount
kubectl --context "$SOURCE_CONTEXT" \
    -n "$NAMESPACE" \
    get serviceaccount "$SERVICE_ACCOUNT" >/dev/null

# Verify that the Secret belongs to the expected ServiceAccount
SECRET_ACCOUNT="$(kubectl --context "$SOURCE_CONTEXT" \
    -n "$NAMESPACE" \
    get secret "$TOKEN_SECRET" \
    -o jsonpath='{.metadata.annotations.kubernetes\.io/service-account\.name}')"

if [[ "$SECRET_ACCOUNT" != "$SERVICE_ACCOUNT" ]]; then
    echo "ERROR: Unexpected ServiceAccount in token Secret" >&2
    exit 1
fi

# Retrieve cluster endpoint
API_SERVER="$(kubectl --context "$SOURCE_CONTEXT" \
    config view --minify \
    -o jsonpath='{.clusters[0].cluster.server}')"

if [[ -n "$API_SERVER_OVERRIDE" ]]; then
    API_SERVER="$API_SERVER_OVERRIDE"
fi

# Retrieve CA certificate
CA_DATA="$(kubectl --context "$SOURCE_CONTEXT" \
    -n "$NAMESPACE" \
    get secret "$TOKEN_SECRET" \
    -o jsonpath='{.data.ca\.crt}')"

# Retrieve and decode ServiceAccount token
SA_TOKEN="$(kubectl --context "$SOURCE_CONTEXT" \
    -n "$NAMESPACE" \
    get secret "$TOKEN_SECRET" \
    -o jsonpath='{.data.token}' | base64 --decode)"

# Validate retrieved data
if [[ -z "$API_SERVER" || -z "$CA_DATA" || -z "$SA_TOKEN" ]]; then
    echo "ERROR: Missing kubeconfig data" >&2
    exit 1
fi

# Prevent accidental overwrite
if [[ -e "$OUTPUT_FILE" || -L "$OUTPUT_FILE" ]]; then
    echo "ERROR: Output file already exists: $OUTPUT_FILE" >&2
    exit 1
fi

# Prepare output directory and temporary file
OUTPUT_DIR="$(dirname "$OUTPUT_FILE")"
mkdir -p "$OUTPUT_DIR"

TEMP_FILE="$(mktemp "$OUTPUT_DIR/.kubeconfig.XXXXXX")"

trap 'rm -f -- "$TEMP_FILE"' EXIT

# Generate kubeconfig
cat > "$TEMP_FILE" <<EOF
apiVersion: v1
kind: Config

clusters:
  - name: ${TARGET_CONTEXT}
    cluster:
      server: ${API_SERVER}
      certificate-authority-data: ${CA_DATA}

users:
  - name: ${SERVICE_ACCOUNT}
    user:
      token: ${SA_TOKEN}

contexts:
  - name: ${TARGET_CONTEXT}
    context:
      cluster: ${TARGET_CONTEXT}
      user: ${SERVICE_ACCOUNT}
      namespace: ${NAMESPACE}

current-context: ${TARGET_CONTEXT}
EOF

unset SA_TOKEN CA_DATA

chmod 600 "$TEMP_FILE"

# Validate generated configuration
kubectl --kubeconfig "$TEMP_FILE" \
    config view --minify >/dev/null

# Validate authentication when using the original endpoint
if [[ -z "$API_SERVER_OVERRIDE" ]]; then
    EXPECTED_IDENTITY="system:serviceaccount:${NAMESPACE}:${SERVICE_ACCOUNT}"

    ACTUAL_IDENTITY="$(kubectl --kubeconfig "$TEMP_FILE" \
        auth whoami \
        -o jsonpath='{.status.userInfo.username}')"

    if [[ "$ACTUAL_IDENTITY" != "$EXPECTED_IDENTITY" ]]; then
        echo "ERROR: Unexpected authenticated identity" >&2
        exit 1
    fi

    echo "Authentication: verified"
else
    echo "Authentication: skipped for overridden endpoint"
    echo "Validate connectivity from the target Jenkins Agent"
fi

# Publish the validated file without overwriting an existing file
ln -- "$TEMP_FILE" "$OUTPUT_FILE"

echo "Kubeconfig generated successfully"
echo "Output: $OUTPUT_FILE"
