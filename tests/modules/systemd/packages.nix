{ config, ... }:
let
  sharePackage = config.lib.test.mkStubPackage {
    name = "dummy-share";
    buildScript = ''
      mkdir -p $out/share/systemd/user
      > $out/share/systemd/user/dummy.service cat <<EOF
      [Service]
      ExecStart=$out/bin/nonexistent
      EOF
    '';
  };
  etcPackage = config.lib.test.mkStubPackage {
    name = "dummy-etc";
    buildScript = ''
      mkdir -p $out/etc/systemd/user
      > $out/etc/systemd/user/etc-dummy.service cat <<EOF
      [Service]
      ExecStart=$out/bin/nonexistent-etc
      EOF
    '';
  };
  libPackage = config.lib.test.mkStubPackage {
    name = "dummy-lib";
    buildScript = ''
      mkdir -p $out/lib/systemd/user
      > $out/lib/systemd/user/lib-dummy.service cat <<EOF
      [Service]
      ExecStart=$out/bin/nonexistent-lib
      EOF
    '';
  };
in
{
  systemd.user.packages = [
    sharePackage
    etcPackage
    libPackage
  ];
  nmt.script = ''
    serviceFile=home-files/.local/share/systemd/user/dummy.service
    assertFileExists "$serviceFile"
    assertFileContent "$serviceFile" ${sharePackage}/share/systemd/user/dummy.service

    etcServiceFile=home-files/.local/share/systemd/user/etc-dummy.service
    assertFileExists "$etcServiceFile"
    assertFileContent "$etcServiceFile" ${etcPackage}/etc/systemd/user/etc-dummy.service

    libServiceFile=home-files/.local/share/systemd/user/lib-dummy.service
    assertFileExists "$libServiceFile"
    assertFileContent "$libServiceFile" ${libPackage}/lib/systemd/user/lib-dummy.service
  '';
}
