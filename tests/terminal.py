"""Run from the checkout with python3 tests/terminal.py (requires pexpect)."""
import os
import subprocess
import tempfile
from pathlib import Path

import pexpect

env = dict(os.environ, TERM="xterm-256color")
with tempfile.TemporaryDirectory() as tmp:
    # Serve local modules to the piped launcher without network access.
    curl = Path(tmp, "curl")
    curl.write_text('#!/bin/bash\ncp "${2#*/main/}" "$4"\n')
    curl.chmod(0o755)
    env["PATH"] = tmp + ":" + env["PATH"]
    for cmd in ("bash autopilot.sh --dry-run", "cat autopilot.sh | bash -s -- --dry-run"):
        child = pexpect.spawn("bash", ["-c", f'before=$(stty -g); {cmd}; echo status=$?; '
                                      '[[ $(stty -g) == "$before" ]] && echo restored'],
                              env=env, encoding="utf8", dimensions=(24, 80), timeout=4)
        child.expect_exact("Enter review")
        assert child.expect(["AUTOPILOT", pexpect.TIMEOUT], timeout=0.3) == 1
        child.send("\033[C")
        child.expect_exact("ID   htop")
        child.send(" ")
        child.expect_exact("1 selected")
        child.send("\r")
        child.expect_exact("Preview only")
        child.send("\r")
        child.expect_exact("Enter review")
        child.setwinsize(9, 40)
        child.send("j")
        child.expect_exact("Resize")
        child.setwinsize(12, 50)
        child.send("j")
        child.expect_exact("Enter review")
        if cmd.startswith("cat"):
            child.sendcontrol("c")
            child.expect_exact("status=130")
        else:
            child.send("q")
            child.expect_exact("status=0")
        child.expect_exact("restored")
        child.expect(pexpect.EOF)
        print("PASS", cmd)

    # Exercise cancellation and a failed live action without invoking real sudo.
    sudo = Path(tmp, "sudo")
    sudo.write_text('#!/bin/bash\n[[ $1 == -n ]]\n')
    sudo.chmod(0o755)
    child = pexpect.spawn("bash", ["autopilot.sh"], env=env, encoding="utf8", timeout=4)
    child.expect_exact("Enter review")
    child.send(" \r")
    child.expect_exact("[y/N]")
    child.send("\r")
    child.expect_exact("Enter review")
    child.send("\r")
    child.expect_exact("[y/N]")
    child.send("y\r")
    child.expect_exact("Stopped at full-upgrade")
    child.send("\rq")
    child.expect(pexpect.EOF)
    print("PASS cancellation and simulated failure")

result = subprocess.run(["bash", "autopilot.sh"], env=env, capture_output=True)
assert result.returncode == 1 and b"interactive terminal" in result.stderr
print("PASS no terminal")
