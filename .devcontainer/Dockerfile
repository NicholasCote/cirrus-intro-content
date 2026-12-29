# The devcontainers Python image ships an apt source for Yarn whose signing key
# no longer verifies, which makes every `apt-get update` fail -- including the
# one the docker-in-docker feature runs, so the Codespace lands in recovery
# mode. Nothing here uses Yarn: drop the source before the features install.
FROM mcr.microsoft.com/devcontainers/python:1-3.12-bookworm

RUN grep -rl 'dl.yarnpkg.com' /etc/apt/sources.list /etc/apt/sources.list.d/ 2>/dev/null \
      | xargs -r rm -f
