"use strict";

(async () => {
    const canvas = document.getElementById("canvas");

    function resize_canvas() {
        canvas.width = canvas.clientWidth;
        canvas.height = canvas.clientHeight;
    }

    await new Promise(r => requestAnimationFrame(r));

    resize_canvas();

    window.addEventListener("resize", resize_canvas);

    const mem_interface = new odin.WasmMemoryInterface();

    const audio_ctx = new AudioContext();
    const effects_gain = audio_ctx.createGain();
    const music_gain = audio_ctx.createGain();
    effects_gain.connect(audio_ctx.destination);
    music_gain.connect(audio_ctx.destination);

    const sounds = {};
    let next_sound_id = 1;
    let current_music = null;

    function bytes_to_base64(bytes) {
        let binary = "";
        const chunk_size = 0x8000;

        for (let i = 0; i < bytes.length; i += chunk_size) {
            binary += String.fromCharCode.apply(null, bytes.subarray(i, i + chunk_size));
        }

        return btoa(binary);
    }

    function base64_to_bytes(base64) {
        const binary = atob(base64);
        const bytes = new Uint8Array(binary.length);

        for (let i = 0; i < binary.length; i++) {
            bytes[i] = binary.charCodeAt(i);
        }

        return bytes;
    }

    const env = {
        _ls_write: (key_ptr, key_len, val_ptr, val_len) => {
            const mem = new Uint8Array(mem_interface.memory.buffer);
            const key = new TextDecoder().decode(mem.subarray(key_ptr, key_ptr + key_len));
            const bytes = mem.subarray(val_ptr, val_ptr + val_len);

            localStorage.setItem(key, bytes_to_base64(bytes));
        },

        _ls_read: (key_ptr, key_len, out_ptr, out_max) => {
            const mem = new Uint8Array(mem_interface.memory.buffer);
            const key = new TextDecoder().decode(mem.subarray(key_ptr, key_ptr + key_len));
            const val = localStorage.getItem(key);

            if (val === null) {
                return 0;
            }

            const bytes = base64_to_bytes(val);
            const len = Math.min(bytes.length, out_max);

            mem.set(bytes.subarray(0, len), out_ptr);

            return len;
        },

        _is_pointer_locked: () => {
            return document.pointerLockElement === canvas;
        },

        _clipboard_write: (text_ptr, text_len) => {
            const mem = new Uint8Array(mem_interface.memory.buffer);
            const text = new TextDecoder().decode(mem.subarray(text_ptr, text_ptr + text_len));

            navigator.clipboard.writeText(text).catch(() => {});
        },

        _sound_load_bytes: (data_ptr, data_len) => {
            const id = next_sound_id++;
            sounds[id] = null;

            const mem = new Uint8Array(mem_interface.memory.buffer);
            const copy = mem.slice(data_ptr, data_ptr + data_len).buffer;
            audio_ctx.decodeAudioData(copy).then(buf => { sounds[id] = buf; });

            return id;
        },

        _sound_unload: (id) => {
            delete sounds[id];
        },

        _sound_play_effects: (id) => {
            const buf = sounds[id];

            if (!buf) {
                return
            }

            const src = audio_ctx.createBufferSource();
            src.buffer = buf;
            src.connect(effects_gain);
            src.start();
        },

        _sound_play_music: (id) => {
            const buf = sounds[id];

            if (!buf) {
                return
            }

            if (current_music) {
                try {
                    current_music.stop();
                } catch {}
            }

            const src = audio_ctx.createBufferSource();
            src.buffer = buf;
            src.loop = true;
            src.connect(music_gain);
            src.start();
            current_music = src;
        },

        _sound_stop_music: () => {
            if (!current_music) {
                return;
            }

            try {
                current_music.stop();
            } catch {}

            current_music = null;
        },

        _sound_set_effects_volume: (vol) => {
            effects_gain.gain.value = vol;
        },

        _sound_set_music_volume: (vol) => {
            music_gain.gain.value = vol;
        },
    };

    await odin.runWasm("binding.wasm", null, {env}, mem_interface);
})();
