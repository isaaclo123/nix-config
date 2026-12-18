{ pkgs, ...}: let
  # manylinux wheels (numpy, scipy, scikit-learn, pycurl, ...) dlopen these from
  # an already-running interpreter. nix-ld only rewrites the ELF interpreter at
  # exec time, so it does not cover that case and the libraries have to be on
  # LD_LIBRARY_PATH itself.
  #
  # Keep this list narrow. Putting all of $NIX_LD_LIBRARY_PATH here shadows the
  # interpreter's own openssl/glibc, which breaks `import ssl` (and therefore
  # anything that talks to PyPI) whenever the Python and nix-ld are built
  # against different nixpkgs revisions. If a wheel needs something else, add
  # that one package here rather than widening to the whole nix-ld tree.
  pythonLibPath = pkgs.lib.makeLibraryPath [ pkgs.stdenv.cc.cc.lib pkgs.zlib ];

  wrappedPython = name: pkgs.writeShellScriptBin name ''
    export LD_LIBRARY_PATH=${pythonLibPath}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
    exec ${pkgs.python3}/bin/python "$@"
  '';
in {
  # https://semyonsinchenko.github.io/ssinchenko/post/using-pyenv-with-nixos/
  home.sessionVariables = {
    PYENV_ROOT="$HOME/.pyenv";
    # pyenv flags to be able to install Python
    CPPFLAGS="-I${pkgs.zlib.dev}/include -I${pkgs.libffi.dev}/include -I${pkgs.readline.dev}/include -I${pkgs.bzip2.dev}/include -I${pkgs.openssl.dev}/include";
    CXXFLAGS="-I${pkgs.zlib.dev}/include -I${pkgs.libffi.dev}/include -I${pkgs.readline.dev}/include -I${pkgs.bzip2.dev}/include -I${pkgs.openssl.dev}/include";
    CFLAGS="-I${pkgs.openssl.dev}/include";
    LDFLAGS="-L${pkgs.zlib.out}/lib -L${pkgs.libffi.out}/lib -L${pkgs.readline.out}/lib -L${pkgs.bzip2.out}/lib -L${pkgs.openssl.out}/lib";
    CONFIGURE_OPTS="-with-openssl=${pkgs.openssl.dev}";
    PYENV_VIRTUALENV_DISABLE_PROMPT="1";
  };

  programs.pyenv.enable = true;

  home.packages = with pkgs; [
    # python3
    (wrappedPython "python")
    (wrappedPython "python3")
    python312Packages.pip
    python312Packages.numpy
    # (pkgs.pipenv.override { python3 = pkgs.python311; })
    pkgs.pipenv

    # gcc
    gnumake
    zlib
    libffi
    readline
    bzip2
    openssl
    ncurses
    openblas
  ];
}
