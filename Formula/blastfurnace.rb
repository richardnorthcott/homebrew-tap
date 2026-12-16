class Blastfurnace < Formula
  desc "Open protocol and server for team posts, tasks and agents"
  homepage "https://github.com/richardnorthcott/blastfurnace"
  url "https://github.com/richardnorthcott/blastfurnace/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "5dbadd67d7576ee056398b0c894d62fbb6bcadcaa8317e476168985fa58f23d0"
  license all_of: ["AGPL-3.0-or-later", "GPL-3.0-or-later"]
  head "https://github.com/richardnorthcott/blastfurnace.git", branch: "main"

  bottle do
    root_url "https://github.com/richardnorthcott/homebrew-tap/releases/download/blastfurnace-0.5.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "7d2c5e0711531a96e684ef6a4a853962b7fa943165d77c23f4e9e4fadd7c05a1"
    sha256 cellar: :any,                 x86_64_linux: "cf7fd3f1a0e7d43ba2f0a5a9384e7572bb7f07fd830c2485b91b9f9aca1f0193"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "openssl@3"
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/blastfurnace-server")
    system "cargo", "install", *std_cargo_args(path: "crates/blastfurnace-cli")
  end

  def caveats
    <<~EOS
      The server keeps its encrypted database and its key (db.key) in
        #{var}/blastfurnace
      Back up db.key somewhere separate: without it the data can't be read.

      The service listens on 127.0.0.1:8640. Register the first account,
      which becomes the server admin:
        BLASTFURNACE_PASSWORD='a long passphrase' blastfurnace register server=http://127.0.0.1:8640 handle=me name="Me"
    EOS
  end

  service do
    run [opt_bin/"blastfurnace-server", "--data", var/"blastfurnace", "serve",
         "--listen", "127.0.0.1:8640", "--name", "Blastfurnace"]
    keep_alive true
    working_dir var/"blastfurnace"
    log_path var/"log/blastfurnace.log"
    error_log_path var/"log/blastfurnace.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/blastfurnace-server --version")
    port = free_port
    pid = spawn bin/"blastfurnace-server", "--data", testpath/"data", "serve",
                "--listen", "127.0.0.1:#{port}", "--name", "Test"
    begin
      sleep 3
      output = shell_output("curl -s http://127.0.0.1:#{port}/.well-known/blastfurnace")
      assert_match "\"protocol\":\"blastfurnace\"", output
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
