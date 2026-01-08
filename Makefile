CURRENT_DIR=$(shell pwd)
APP=$(shell basename ${CURRENT_DIR} | tr '[:upper:]' '[:lower:]')
APP_CMD_DIR=${CURRENT_DIR}/cmd
REGISTRY=registry.gitlab.com
TAG=latest
ENV_TAG=latest
PROJECT_NAME=dark.uz

docker-login:
	docker login -u ${REGISTRY_USER} -p ${REGISTRY_PASSWORD} ${REGISTRY}

build-image:
	docker build -t ${REGISTRY}/${PROJECT_NAME}/${APP}:${TAG} .
	docker tag ${REGISTRY}/${PROJECT_NAME}/${APP}:${TAG} ${REGISTRY}/${PROJECT_NAME}/${APP}:${ENV_TAG}

push-image:
	docker push ${REGISTRY}/${PROJECT_NAME}/${APP}:${TAG}
	docker push ${REGISTRY}/${PROJECT_NAME}/${APP}:${ENV_TAG}

clear-image:
	docker rmi ${REGISTRY}/${PROJECT_NAME}/${APP}:${TAG}
	docker rmi ${REGISTRY}/${PROJECT_NAME}/${APP}:${ENV_TAG}

