package tool

import "core:fmt"
import "core:os"

MSDF_ATLAS_GEN_URL :: "https://github.com/Chlumsky/msdf-atlas-gen/releases/download/v1.4/msdf-atlas-gen-1.4-win64.zip"
MSDF_ATLAS_GEN_DIR_PATH :: BUILD_VENDOR_DIR_PATH + "/msdf_atlas_gen"
MSDF_ATLAS_GEN_ZIP_PATH :: MSDF_ATLAS_GEN_DIR_PATH + "/msdf_atlas_gen.zip"
MSDF_ATLAS_GEN_EXE_PATH :: MSDF_ATLAS_GEN_DIR_PATH + "/msdf_atlas_gen.exe"

download_msdf_atlas_gen :: proc(log: bool = true) -> bool {
    os.make_directory_all(MSDF_ATLAS_GEN_DIR_PATH)

    if !os.exists(MSDF_ATLAS_GEN_EXE_PATH) {
        if !download_file(MSDF_ATLAS_GEN_URL, MSDF_ATLAS_GEN_ZIP_PATH, log) {
            return false
        }

        defer os.remove(MSDF_ATLAS_GEN_ZIP_PATH)

        if !unpack_file(MSDF_ATLAS_GEN_ZIP_PATH, MSDF_ATLAS_GEN_DIR_PATH, 1, log) {
            return false
        }

        OLD_PATH :: MSDF_ATLAS_GEN_DIR_PATH + "/msdf-atlas-gen.exe"
        NEW_PATH :: MSDF_ATLAS_GEN_EXE_PATH

        error := os.rename(OLD_PATH, NEW_PATH)

        if error != nil {
            if log {
                fmt.printfln("ERROR: Failed to rename file from '%s' to '%s'", OLD_PATH, NEW_PATH)
            }

            return false
        }
    }

    return true
}

generate_font :: proc(ttf_url: string, name: string, output_dir_path: string, log: bool = true) -> bool {
    assert(ODIN_OS == .Windows, "generate_font() is not supported on your OS")

    if !download_msdf_atlas_gen() {
        return false
    }

    ttf_path := join_path(BUILD_TEMP_DIR_PATH, join_filename(name, "ttf"))

    os.make_directory_all(BUILD_TEMP_DIR_PATH)

    if !download_file(ttf_url, ttf_path, log) {
        return false
    }

    defer os.remove(ttf_path)

    os.make_directory_all(output_dir_path)

    ok := run_command(
        MSDF_ATLAS_GEN_EXE_PATH,
        "-font", ttf_path,
        "-type", "mtsdf",
        "-format", "png",
        "-pxrange", "8",
        "-chars", "[0x20, 0xFF], [0x400, 0x4FF]",
        "-json", join_path(output_dir_path, join_filename(name, "json")),
        "-imageout", join_path(output_dir_path, join_filename(name, "png")),
    )

    if !ok && log {
        fmt.printfln("ERROR: Failed to generate font atlas from: '%s' to '%s'", ttf_path, output_dir_path)
    }

    return ok
}
