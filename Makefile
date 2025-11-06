#=====================================================================
#  Makefile – build & use the Waymo Protoc container
#=====================================================================

# ------------------ Configuration ------------------
APPTAINER  := apptainer            # or 'singularity' if you prefer
IMAGE      := waymo_protoc.sif
DEF_FILE   := waymo-def.def
REPO       := $(CURDIR)/waymo-open-dataset        # path to the repo you cloned
MOUNT_PATH := /opt/waymo     # inside the container where the repo will live

# ------------------ Targets -----------------------

.PHONY: all clean build run compile

all: build

# 1️⃣  Build the SIF image
build:
	$(APPTAINER) build $(IMAGE) $(DEF_FILE)

# 2️⃣  Run an interactive shell inside the container
run: build
	# Launch a new shell
	$(APPTAINER) shell $(IMAGE)

# 3️⃣  Compile the .proto files
#
#    We bind‑mount the host repository into the container, then
#    run the protoc command so that the generated Python files land
#    back in your host filesystem (they’re written into the repo).
#
compile: build
	$(APPTAINER) exec \
		-B $(REPO):$(MOUNT_PATH) \
		$(IMAGE) \
		bash -c '\
			cd $(MOUNT_PATH) && \
			protoc -I src \
				--python_out=src/waymo_open_dataset/protos \
				src/waymo_open_dataset/protos/*.proto'

# 4️⃣  Optional: clean up the generated files
clean:
	rm -f $(IMAGE)