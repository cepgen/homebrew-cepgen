# Template of the Homebrew formula, rendered by .github/scripts/homebrew-formula for every release.
# 1.4.0pre4, 1.4.0pre4, f427c6f565cd206456ead08e0d0ccd111ee575cf0af81f3aa7ba7bcda621147a and cepgen/cepgen are substituted; nothing else should need to change from release to release.
class Cepgen < Formula
  desc "Generic central exclusive processes event generator"
  homepage "https://github.com/cepgen/cepgen"
  url "https://github.com/cepgen/cepgen/archive/refs/tags/1.4.0pre4.tar.gz"
  version "1.4.0pre4"
  sha256 "f427c6f565cd206456ead08e0d0ccd111ee575cf0af81f3aa7ba7bcda621147a"
  license "GPL-3.0-or-later"
  head "https://github.com/cepgen/cepgen.git", branch: "main"

  depends_on "cmake" => :build
  depends_on "boost"
  depends_on "gcc" # gfortran at build time, libgfortran at run time
  depends_on "gsl"
  depends_on "ninja" => :build
  depends_on "pybind11" => :build
  depends_on "python@3.14"

  def install
    args = %W[
      -DCMAKE_BUILD_UTILS=ON
      -DCMAKE_BUILD_TESTS=OFF
      -DCEPGEN_EXTRA_SEARCH_PATHS=#{HOMEBREW_PREFIX}/lib;#{HOMEBREW_PREFIX}/share/CepGen
      -DPython_EXECUTABLE=#{Formula["python@3.14"].opt_bin}/python3.14
    ]
    # tarballs carry no git metadata: the version is imposed by the formula
    args << "-DCEPGEN_VERSION_OVERRIDE=#{version}" if build.stable?

    # the add-on and process libraries do not link against the core library, which Linux tolerates but the macOS
    # linker does not: let their CepGen symbols be resolved when they are loaded. The headerpad flag is Homebrew's
    # own default, repeated since this variable replaces it.
    args << "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-headerpad_max_install_names -Wl,-undefined,dynamic_lookup" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", "-G", "Ninja", *std_cmake_args, *args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    # the executable and its plugins must be found without any CEPGEN_PATH
    output = pipe_output("#{bin}/cepgen --help 2>&1")
    assert_match(/cepgen/i, output)
    refute_match(/Failed to load/i, output)
  end
end
