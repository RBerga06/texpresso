const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const common = b.addLibrary(.{
        .name = "common",
        .root_module = b.createModule(.{ .optimize = optimize, .target = target, .link_libc = true }),
        .linkage = .static,
    });
    common.root_module.addCSourceFiles(.{
        .root = b.path("src/common"),
        .files = &.{ "utils.c", "tectonic_provider.c", "texlive_provider.c" },
    });
    common.root_module.addIncludePath(b.path("src/include"));
    b.installArtifact(common);

    const dvi = b.addLibrary(.{
        .name = "mydvi",
        .root_module = b.createModule(.{ .optimize = optimize, .target = target, .link_libc = true }),
        .linkage = .static,
    });
    dvi.root_module.addCSourceFiles(.{
        .root = b.path("src/dvi"),
        .files = &.{
            "dvi_context.c", "dvi_interp.c",    "dvi_prim.c",       "dvi_special.c",
            "dvi_scratch.c", "dvi_fonttable.c", "dvi_resmanager.c", "tex_tfm.c",
            "tex_fontmap.c", "tex_vf.c",        "tex_enc.c",        "vstack.c",
            "pdf_lexer.c",
        },
    });
    dvi.root_module.addIncludePath(b.path("src/include"));
    dvi.root_module.linkSystemLibrary("freetype2", .{ .needed = true });
    dvi.root_module.linkSystemLibrary("mupdf", .{ .needed = true });
    dvi.root_module.linkSystemLibrary("mupdf-third", .{ .needed = true });
    b.installArtifact(dvi);

    const frontend = b.addExecutable(.{
        .name = "texpresso",
        .root_module = b.createModule(.{
            .optimize = optimize,
            .target = target,
            .link_libc = true,
            .pic = true,
            .sanitize_c = .full,
        }),
    });
    frontend.root_module.addCSourceFiles(.{
        .root = b.path("src/frontend"),
        .files = &.{
            "sprotocol.c",
            "state.c",
            "fs.c",
            "incdvi.c",
            "myabort.c",
            "renderer.c",
            "engine_tex.c",
            "engine_pdf.c",
            "engine_dvi.c",
            "synctex.c",
            "prot_parser.c",
            "sexp_parser.c",
            "json_parser.c",
            "editor.c",
            "driver.c",
            "main.c",
            "logo.c",
        },
    });
    frontend.root_module.addIncludePath(b.path("src/dvi/"));
    frontend.root_module.addIncludePath(b.path("src/include/"));
    frontend.root_module.linkLibrary(common);
    frontend.root_module.linkLibrary(dvi);
    frontend.root_module.linkSystemLibrary("z", .{ .needed = true });
    frontend.root_module.linkSystemLibrary("SDL2", .{ .needed = true });
    b.installArtifact(frontend);

    const dpx = b.addLibrary(.{
        .name = "mydpx",
        .root_module = b.createModule(.{
            .optimize = optimize,
            .target = target,
        }),
        .linkage = .static,
    });
    dpx.root_module.addCSourceFiles(.{
        .root = b.path("src/engine/dpx"),
        .files = &.{
            "dpx-agl.c",
            "dpx-bmpimage.c",
            "dpx-cff.c",
            "dpx-cff_dict.c",
            "dpx-cid.c",
            "dpx-cidtype0.c",
            "dpx-cidtype2.c",
            "dpx-cmap.c",
            "dpx-cmap_read.c",
            "dpx-cmap_write.c",
            "dpx-cs_type2.c",
            "dpx-dpxconf.c",
            "dpx-dpxcrypt.c",
            "dpx-dpxfile.c",
            "dpx-dpxutil.c",
            "dpx-dvi.c",
            "dpx-dvipdfmx.c",
            "dpx-epdf.c",
            "dpx-error.c",
            "dpx-fontmap.c",
            "dpx-jp2image.c",
            "dpx-jpegimage.c",
            "dpx-mem.c",
            "dpx-mfileio.c",
            "dpx-mpost.c",
            "dpx-mt19937ar.c",
            "dpx-numbers.c",
            "dpx-otl_opt.c",
            "dpx-pdfcolor.c",
            "dpx-pdfdev.c",
            "dpx-pdfdoc.c",
            "dpx-pdfdraw.c",
            "dpx-pdfencoding.c",
            "dpx-pdfencrypt.c",
            "dpx-pdffont.c",
            "dpx-pdfnames.c",
            "dpx-pdfobj.c",
            "dpx-pdfparse.c",
            "dpx-pdfresource.c",
            "dpx-pdfximage.c",
            "dpx-pkfont.c",
            "dpx-pngimage.c",
            "dpx-pst.c",
            "dpx-pst_obj.c",
            "dpx-sfnt.c",
            "dpx-spc_color.c",
            "dpx-spc_dvipdfmx.c",
            "dpx-spc_dvips.c",
            "dpx-spc_html.c",
            "dpx-spc_misc.c",
            "dpx-spc_pdfm.c",
            "dpx-spc_tpic.c",
            "dpx-spc_util.c",
            "dpx-spc_xtx.c",
            "dpx-specials.c",
            "dpx-subfont.c",
            "dpx-t1_char.c",
            "dpx-t1_load.c",
            "dpx-tfm.c",
            "dpx-truetype.c",
            "dpx-tt_aux.c",
            "dpx-tt_cmap.c",
            "dpx-tt_glyf.c",
            "dpx-tt_gsub.c",
            "dpx-tt_post.c",
            "dpx-tt_table.c",
            "dpx-type0.c",
            "dpx-type1.c",
            "dpx-type1c.c",
            "dpx-unicode.c",
            "dpx-vf.c",
        },
    });
    dpx.root_module.addIncludePath(b.path("src/engine/include"));
    dpx.root_module.linkSystemLibrary("png", .{ .needed = true });
    b.installArtifact(dpx);

    const engine = b.addExecutable(.{
        .name = "texpresso-xetex",
        .root_module = b.createModule(.{
            .optimize = optimize,
            .target = target,
            .link_libc = true,
            .link_libcpp = true,
            .pic = true,
        }),
    });
    engine.root_module.addCSourceFiles(.{
        .root = b.path("src/engine/engine"),
        .files = &.{
            "xetex-engine-interface.c",
            "xetex-errors.c",
            "xetex-ext.c",
            "xetex-ini.c",
            "xetex-io.c",
            "xetex-linebreak.c",
            "xetex-macos.c",
            "xetex-math.c",
            "xetex-output.c",
            "xetex-pagebuilder.c",
            "xetex-pic.c",
            "xetex-scaledmath.c",
            "xetex-shipout.c",
            "xetex-stringpool.c",
            "xetex-synctex.c",
            "xetex-texmfmp.c",
            "xetex-xetex0.c",
            "xetex-XeTeXOTMath.cpp",
            "teckit-Engine.cpp",
        },
    });
    engine.root_module.addCSourceFiles(.{
        .root = b.path("src/engine/layout"),
        .files = &.{
            "xetex-XeTeXFontInst.cpp",
            "xetex-XeTeXFontInst_Mac.cpp",
            "xetex-XeTeXFontMgr.cpp",
            "xetex-XeTeXFontMgr_FC.cpp",
            "xetex-XeTeXFontMgr_Mac.mm",
            "xetex-XeTeXLayoutInterface.cpp",
        },
    });
    engine.root_module.addCSourceFiles(.{
        .root = b.path("src/engine/main"),
        .files = &.{
            "fork.c", "formats.c", "main.c", "texpresso_protocol.c", "zlib_md5.c",
        },
    });
    engine.root_module.addIncludePath(b.path("src/engine/dpx"));
    engine.root_module.addIncludePath(b.path("src/engine/include"));
    engine.root_module.addIncludePath(b.path("src/engine/layout"));
    engine.root_module.addIncludePath(b.path("src/include"));
    engine.root_module.linkLibrary(common);
    engine.root_module.linkLibrary(dpx);
    engine.root_module.linkSystemLibrary("z", .{ .needed = true });
    engine.root_module.linkSystemLibrary("icu-uc", .{ .needed = true });
    engine.root_module.linkSystemLibrary("harfbuzz", .{ .needed = true });
    engine.root_module.linkSystemLibrary("freetype2", .{ .needed = true });
    engine.root_module.linkSystemLibrary("graphite2", .{ .needed = true });
    engine.root_module.linkSystemLibrary("png", .{ .needed = true });
    switch (target.result.os.tag) {
        .macos => {
            engine.root_module.addCMacro("XETEX_MAC", "");
            engine.root_module.linkFramework("Foundation", .{});
            engine.root_module.linkFramework("CoreFoundation", .{});
            engine.root_module.linkFramework("CoreGraphics", .{});
            engine.root_module.linkFramework("CoreText", .{});
            engine.root_module.linkFramework("AppKit", .{});
        },
        else => {},
    }
    b.installArtifact(engine);

    const run = b.addRunArtifact(frontend);
    run.addPassthruArgs();

    const run_step = b.step("run", "Run the artifact");
    run_step.dependOn(&run.step);
}
