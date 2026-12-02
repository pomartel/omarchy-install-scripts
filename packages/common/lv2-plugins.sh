# YADM provides each laptop's speaker tuning in ~/.config/pipewire/pipewire.conf.d
# as hostname alternates; the filter chain loads these LV2 plugins.
#
# The files were generated with speaker-tuning-to-easyeffects at commit
# 9bc7eceea6ae6af4c05e4cea1ea8722ad9240e41 (--profile music --variant balanced
# --prefix Speaker-<hostname>). Lenovo's tuning comes from
# tools/fetch_driver/get_lenovo_dax_xml.py; Asus's is the UX5406SA XML from
# issue #29 (comment 5439844469, sha256 7ff50507...417e) with
# --disable bass-enhancer and --target-sink set to the SOF SoundWire speaker sink.
omarchy-pkg-add lsp-plugins-lv2 calf
