const FLAGS: [&str; 16] = [
    "-W4",
    "-GR-",
    "-EHsc",
    "-Gy",
    "-Gw",
    "-utf-8",
    "-permissive-",
    "-Zc:__cplusplus",
    "-Zc:inline",
    "-bigobj",
    "-GS",
    "-Oi",
    "-Ot",
    "-sdl",
    "-volatile:iso",
    "-fp:precise",
];

fn main() {
    let out = std::env::args().nth(1).unwrap();
    let mut build = cc::Build::new();
    build
        .out_dir(out)
        .opt_level(0)
        .target("x86_64-pc-windows-msvc")
        .host("x86_64-pc-windows-msvc")
        .cargo_metadata(false);
    for flag in FLAGS {
        build.flag_if_supported(flag);
    }
    let tool = build.try_get_compiler().unwrap();
    let lost: Vec<&str> = FLAGS
        .into_iter()
        .filter(|flag| !tool.args().iter().any(|arg| arg == flag))
        .collect();
    println!("{}", lost.join(" "));
}
