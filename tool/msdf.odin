package tool

import "core:fmt"
import "core:os"

MSDF_ATLAS_GEN_URL :: "https://github.com/Chlumsky/msdf-atlas-gen/releases/download/v1.4/msdf-atlas-gen-1.4-win64.zip"
MSDF_ATLAS_GEN_ZIP_NAME :: "msdf-atlas-gen.zip"
MSDF_ATLAS_GEN_EXE_NAME :: "msdf-atlas-gen.exe"

generate_font :: proc(bin_dir_path: string, temp_dir_path: string, ttf_url: string, out_dir_path: string, name: string, log: bool = true) -> bool {
    assert(ODIN_OS == .Windows, "generate_font() is not supported on your OS")

    os.make_directory_all(bin_dir_path)
    os.make_directory_all(temp_dir_path)
    os.make_directory_all(out_dir_path)

    msdf_atlas_gen_exe_path := join_path(bin_dir_path, MSDF_ATLAS_GEN_EXE_NAME)

    if !os.exists(msdf_atlas_gen_exe_path) {
        msdf_atlas_gen_zip_path := join_path(bin_dir_path, MSDF_ATLAS_GEN_ZIP_NAME)

        if !download_file(MSDF_ATLAS_GEN_URL, msdf_atlas_gen_zip_path, log) {
            return false
        }

        defer os.remove(msdf_atlas_gen_zip_path)

        if !unpack_file(msdf_atlas_gen_zip_path, bin_dir_path, 1, log) {
            return false
        }
    }

    ttf_path := join_path(temp_dir_path, join_filename(name, "ttf"))

    if !download_file(ttf_url, ttf_path, log) {
        return false
    }

    defer os.remove(ttf_path)

    ok := run_command(
        msdf_atlas_gen_exe_path,
        "-font", ttf_path,
        "-type", "mtsdf",
        "-format", "png",
        "-pxrange", "8",
        "-chars", "[0x20, 0xFF], [0x400, 0x4FF]",
        "-json", join_path(out_dir_path, join_filename(name, "json")),
        "-imageout", join_path(out_dir_path, join_filename(name, "png")),
    )

    if !ok && log {
        fmt.printfln("ERROR: Failed to generate font atlas from: '%s' to '%s'", ttf_path, out_dir_path)
    }

    return ok
}
