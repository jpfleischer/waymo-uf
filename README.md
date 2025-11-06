```bash
git clone https://github.com/waymo-research/waymo-open-dataset.git

#make the container
make

#now do these commands.

APPTAINER=apptainer
REPO="$PWD/waymo-open-dataset"
MNT="/opt/waymo"

$APPTAINER exec -B "$REPO":"$MNT":rw waymo_protoc.sif bash -lc '
  set -euo pipefail
  cd "'"$MNT"'"

  # ensure packages exist
  touch src/__init__.py src/waymo_open_dataset/__init__.py src/waymo_open_dataset/protos/__init__.py

  # find ALL .proto files (both the top-level and protos/)
  mapfile -t PROTOS < <(find src/waymo_open_dataset -name "*.proto" -print)

  # compile everything to the repo src root (protoc will place files by package)
  protoc -I src --python_out=src "${PROTOS[@]}"

  echo "✅ Regenerated *_pb2.py for ALL protos."
  # show the key one we were missing:
  ls -l src/waymo_open_dataset/dataset_pb2.py
'


```