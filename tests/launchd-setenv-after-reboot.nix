{ config, pkgs, ... }:

{
  system.primaryUser = "test-launchd-user";

  launchd.user.envVariables.FOO = "42";
  launchd.user.envVariables.BAR = "43 44";

  test = ''
    echo checking user env variables are set by a user agent >&2
    plist=$(sed 's/^[[:space:]]*//' ${config.out}/user/Library/LaunchAgents/org.nixos.launchd-user-env-variables.plist | tr -d '\n')
    grep -F '<key>ProgramArguments</key><array><string>/bin/launchctl</string><string>setenv</string><string>BAR</string><string>43 44</string><string>FOO</string><string>42</string></array>' <<< "$plist"
    grep -F '<key>RunAtLoad</key><true/>' <<< "$plist"

    echo checking activation does not set user env variables itself >&2
    (! grep "launchctl setenv" ${config.out}/activate)
  '';
}
