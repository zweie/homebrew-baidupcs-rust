class BaidupcsRust < Formula
  desc "百度网盘第三方客户端（Rust + Vue3）"
  homepage "https://github.com/komorebiCarry/BaiduPCS-Rust"
  url "https://github.com/komorebiCarry/BaiduPCS-Rust/releases/download/v2.4.2/BaiduPCS-Rust-v2.4.2-macos-arm64.zip"
  sha256 "6594d3744da44b87eba817ac10fb11a0ac911f4757e3c61a48de34a4c7370ff6"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on :macos

  resource "license" do
    url "https://raw.githubusercontent.com/komorebiCarry/BaiduPCS-Rust/v2.4.2/LICENSE"
    sha256 "e16b4327f1906f93d4ef790ba2deaadd149a60371d77aee091cce33c4d7b4477"
  end

  def install
    libexec.install Dir["*"]

    data_root = var/"baidupcs-rust"
    %w[config data wal logs downloads].each do |d|
      (data_root/d).mkpath
    end
    chmod 0700, data_root/"config"

    (bin/"baidupcs-rust").write <<~EOS
      #!/bin/bash
      cd "#{data_root}" || exit 1
      exec "#{libexec}/baidu-netdisk-rust" "$@"
    EOS
    chmod 0755, bin/"baidupcs-rust"

    resource("license").stage do
      pkgshare.install "LICENSE"
    end
  end

  service do
    run [opt_bin/"baidupcs-rust"]
    working_dir var/"baidupcs-rust"
    keep_alive true
    log_path var/"log/baidupcs-rust.log"
    error_log_path var/"log/baidupcs-rust.log"
    environment_variables HTTP_PROXY: "", HTTPS_PROXY: "", ALL_PROXY: "",
                           http_proxy: "", https_proxy: "", all_proxy: "",
                           NO_PROXY: "*"
  end

  test do
    assert_predicate bin/"baidupcs-rust", :executable?
    assert_predicate libexec/"baidu-netdisk-rust", :executable?
    assert_path_exists libexec/"frontend/index.html"
    assert_predicate var/"baidupcs-rust/config", :directory?
  end
end
