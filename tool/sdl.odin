package tool

import "core:fmt"
import "core:os"

is_sdl_built :: proc(sdl_dir_path: string) -> bool {
    when ODIN_OS == .Windows {
        if os.exists(join_path(sdl_dir_path, "build", "Release", "SDL3.dll")) {
            return true
        }

        return false
    } else when ODIN_OS == .Linux {
        return false
    } else {
        panic("is_sdl_built() is not supported on your OS")
    }
}

build_sdl :: proc(sdl_dir_path: string, sdl_version: string) -> bool {
    if is_sdl_built(sdl_dir_path) {
        fmt.println("SDL is already built")

        return true
    }

    clone_sdl :: proc(path: string, branch: string) {
        if !os.exists(path) {
            git_clone("https://github.com/libsdl-org/SDL.git", path)
        }

        git_checkout(branch, path)
    }

    sdl_build_dir_path := join_path(sdl_dir_path, "build")

    when ODIN_OS == .Windows {
        vsdevcmd_file_path := get_vsdevcmd_bat_path()

        if vsdevcmd_file_path == "" {
            fmt.println("ERROR: vsdevcmd.bat was not found")

            return false
        }

        clone_sdl(sdl_dir_path, sdl_version)

        run_script(concat_string(
            "@call ", quote_string(vsdevcmd_file_path), " -arch=x64 -host_arch=x64\n",
            "@cmake -S ", quote_string(sdl_dir_path), " -B ", quote_string(sdl_build_dir_path), "\n",
            "@cmake --build ", quote_string(sdl_build_dir_path), " --config Release\n",
        ))

        return true
    } else when ODIN_OS == .Linux {
        clone_sdl(sdl_dir_path, sdl_version)

        run_command("cmake", "-S", sdl_dir_path, "-B", sdl_build_dir_path, "-G", "Ninja", "-DCMAKE_BUILD_TYPE=Release")
        run_command("cmake", "--build", sdl_build_dir_path)
        run_command("sudo", "cmake", "--install", sdl_build_dir_path)
        run_command("sudo", "ldconfig")

        return true
    } else {
        panic("build_sdl() is not supported on your OS")
    }
}

copy_sdl_lib_files :: proc(sdl_dir_path: string, target_dir_path: string) {
    assert(ODIN_OS == .Windows, "copy_sdl_lib_files() is not supported on your OS")

    os.copy_file(
        join_path(target_dir_path, "SDL3.dll"),
        join_path(sdl_dir_path, "build", "Release", "SDL3.dll"),
    )

    os.copy_file(
        join_path(target_dir_path, "SDL3.lib"),
        join_path(sdl_dir_path, "build", "Release", "SDL3.lib"),
    )
}

download_sdl_lib_files :: proc(target_dir_path: string) {
    assert(ODIN_OS == .Windows, "download_sdl_lib_files() is not supported on your OS")

    download_file(
        "https://raw.githubusercontent.com/odin-lang/Odin/master/vendor/sdl3/SDL3.dll",
        join_path(target_dir_path, "SDL3.dll"),
    )

    download_file(
        "https://raw.githubusercontent.com/odin-lang/Odin/master/vendor/sdl3/SDL3.lib",
        join_path(target_dir_path, "SDL3.lib"),
    )
}
