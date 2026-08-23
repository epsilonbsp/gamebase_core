package tool

import "core:fmt"
import "core:os"

build_sdl :: proc(sdl_dir_path: string, sdl_version: string, output_dir_path: string) -> bool {
    when ODIN_OS != .Windows && ODIN_OS != .Linux {
        panic("build_sdl() is not supported on your OS")
    }

    is_sdl_built :: proc(sdl_dir_path: string) -> bool {
        when ODIN_OS == .Windows {
            if os.exists(join_path(sdl_dir_path, "build", "Release", "SDL3.dll")) {
                return true
            }

            return false
        } else {
            return false
        }
    }

    clone_sdl :: proc(path: string, branch: string) {
        if !os.exists(path) {
            git_clone("https://github.com/libsdl-org/SDL.git", path)
        }

        git_checkout(branch, path)
    }

    copy_sdl_lib_files :: proc(sdl_dir_path: string, output_dir_path: string) {
        when ODIN_OS == .Windows{
            os.copy_file(
                join_path(output_dir_path, "SDL3.dll"),
                join_path(sdl_dir_path, "build/Release/SDL3.dll"),
            )

            os.copy_file(
                join_path(output_dir_path, "SDL3.lib"),
                join_path(sdl_dir_path, "build/Release/SDL3.lib"),
            )
        }
    }

    if is_sdl_built(sdl_dir_path) {
        copy_sdl_lib_files(sdl_dir_path, output_dir_path)

        return true
    }

    sdl_build_dir_path := join_path(sdl_dir_path, "build")

    #partial switch ODIN_OS {
    case .Windows:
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

        copy_sdl_lib_files(sdl_dir_path, output_dir_path)
    case .Linux:
        clone_sdl(sdl_dir_path, sdl_version)

        run_command("cmake", "-S", sdl_dir_path, "-B", sdl_build_dir_path, "-G", "Ninja", "-DCMAKE_BUILD_TYPE=Release")
        run_command("cmake", "--build", sdl_build_dir_path)
        run_command("sudo", "cmake", "--install", sdl_build_dir_path)
        run_command("sudo", "ldconfig")
    case:
        return false
    }

    return true
}
