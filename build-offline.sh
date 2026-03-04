#!/bin/sh

echo "======================================"
echo " OFFLINE BUILD STARTING "
echo "======================================"

IMAGE_NAME="eclipse-temurin:11-jre"

echo "Checking base image..."

if ! docker image inspect $IMAGE_NAME > /dev/null 2>&1; then
  echo "Loading base image from eclipse-temurin.tar..."
  docker load -i eclipse-temurin.tar
else
  echo "Base image already loaded"
fi

echo "Building SoapUI runner image..."
docker build --network=none -t soapui-runner .

echo "======================================"
echo " BUILD COMPLETE "
echo "======================================"
