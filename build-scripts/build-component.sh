#!/bin/bash

set -ex

DIR=$(realpath "$(dirname "${0}")")
export BUILD_SCRIPTS_DIR="${DIR}"
source "${DIR}/lib.sh"

BUILD_DIRECTORY="${CRAFT_PART_BUILD:-${SNAPCRAFT_PART_BUILD:-${DIR}/.build}}"
INSTALL_DIRECTORY="${CRAFT_PART_INSTALL:-${SNAPCRAFT_PART_INSTALL:-${DIR}/.install}}"

mkdir -p "${BUILD_DIRECTORY}" "${INSTALL_DIRECTORY}"

COMPONENT_NAME="${1}"
COMPONENT_DIRECTORY="${DIR}/components/${COMPONENT_NAME}"

GIT_REPOSITORY="$(cat "${COMPONENT_DIRECTORY}/repository")"
GIT_TAG="$(cat "${COMPONENT_DIRECTORY}/version")"

COMPONENT_BUILD_DIRECTORY="${BUILD_DIRECTORY}/${COMPONENT_NAME}"

# cleanup git repository if we cannot git checkout to the build tag
if [ -d "${COMPONENT_BUILD_DIRECTORY}" ]; then
  cd "${COMPONENT_BUILD_DIRECTORY}"
  if ! git reset --hard "${GIT_TAG}"; then
    cd "${BUILD_DIRECTORY}"
    rm -rf "${COMPONENT_BUILD_DIRECTORY}"
  fi
fi

if [ ! -d "${COMPONENT_BUILD_DIRECTORY}" ]; then
  retry 5 5 git clone "${GIT_REPOSITORY}" --depth 1 -b "${GIT_TAG}" "${COMPONENT_BUILD_DIRECTORY}"
fi

cd "${COMPONENT_BUILD_DIRECTORY}"
COMPONENT_REVISION="$(git rev-parse HEAD)"
echo "Building ${COMPONENT_NAME} at commit ${COMPONENT_REVISION}"
# Persist the pre-patch commit outside the repo so VCS stamping stays clean.
printf '%s\n' "${COMPONENT_REVISION}" > "${BUILD_DIRECTORY}/${COMPONENT_NAME}.revision"
git config user.name "K8s builder bot"
git config user.email "k8s-bot@canonical.com"

if [ -e "${COMPONENT_DIRECTORY}/pre-patch.sh" ]; then
  bash -xe "${COMPONENT_DIRECTORY}/pre-patch.sh"
fi

for patch in $(python3 "${DIR}/print-patches-for.py" "${COMPONENT_NAME}" "${GIT_TAG}"); do
  git am "${patch}"
done

bash -xe "${COMPONENT_DIRECTORY}/build.sh" "${INSTALL_DIRECTORY}" "${GIT_TAG}"
