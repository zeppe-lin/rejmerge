conf = configuration_data()

foreach k, v: pkg_meta + install_paths
  conf.set(k, v)
endforeach

rejmerge = configure_file(
  input: 'rejmerge.in',
  output: 'rejmerge',
  configuration: conf,
  install: true,
  install_dir: install_paths['SBINDIR'],
  install_mode: 'rwxr-xr-x',
)
