#!/bin/bash
# Installs the .NET SDK in a Claude Code cloud environment (Ubuntu 24.04, runs as root).
# Ruby, Node and PostgreSQL come preinstalled there; .NET does not.
# Needs these hosts in the environment's allowed domains:
#   dot.net, builds.dotnet.microsoft.com, api.nuget.org

set -euo pipefail

channel="${DOTNET_CHANNEL:-8.0}"
install_dir=/usr/local/share/dotnet

curl -fsSL https://dot.net/v1/dotnet-install.sh -o /tmp/dotnet-install.sh
bash /tmp/dotnet-install.sh --channel "$channel" --install-dir "$install_dir"

ln -sf "$install_dir/dotnet" /usr/local/bin/dotnet

cat >/etc/profile.d/claude-dotnet.sh <<PROFILE
export DOTNET_ROOT=$install_dir
export DOTNET_CLI_TELEMETRY_OPTOUT=1
export DOTNET_NOLOGO=1
PROFILE

dotnet --version
