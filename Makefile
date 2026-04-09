DIST_DIR := dist

ifeq ($(OS),Windows_NT)
    RM    = powershell -Command "Remove-Item -Recurse -Force -ErrorAction SilentlyContinue"
    MKDIR = powershell -Command "New-Item -ItemType Directory -Force -Path"
else
    RM    = rm -rf
    MKDIR = mkdir -p
endif

.PHONY: all build18 build17 clean

all: build18 build17

build18:
	$(MKDIR) $(DIST_DIR)
	docker build \
	    --build-arg BASE_IMAGE=registry.astralinux.ru/library/astra/ubi18:1.8.5 \
	    --build-arg VERSION=18 \
	    -t astra-wsl:1.8.5 .
	docker create --name astra-wsl-export astra-wsl:1.8.5 /bin/true
	docker export astra-wsl-export -o $(DIST_DIR)/AstraSE18-1.8.5.wsl
	docker rm astra-wsl-export

build17:
	$(MKDIR) $(DIST_DIR)
	docker build \
	    --build-arg BASE_IMAGE=registry.astralinux.ru/library/astra/ubi17:1.7.5 \
	    --build-arg VERSION=17 \
	    -t astra-wsl:1.7.5 .
	docker create --name astra-wsl-export astra-wsl:1.7.5 /bin/true
	docker export astra-wsl-export -o $(DIST_DIR)/AstraSE17-1.7.5.wsl
	docker rm astra-wsl-export

clean:
	$(RM) $(DIST_DIR)
	docker rmi -f astra-wsl:1.8.5 astra-wsl:1.7.5