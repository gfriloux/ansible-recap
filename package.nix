{ lib, pkgs, writeShellApplication, ... }:

writeShellApplication {
  name = "ansible-recap";
  text = (builtins.readFile ./ansible-recap);
  runtimeInputs = with pkgs; [
    bash
    jq
    glow
  ];

  meta = with lib; {
    description = "Summarize changes, failures and unreachable hosts from an ansible JSON result";
    license = licenses.gpl3Only;
    platforms = platforms.all;
    mainProgram = "ansible-recap";
  };
}
