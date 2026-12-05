if get_option('manpages')
  scdoc = find_program('scdoc')
  man_conf = configuration_data()

  foreach k, v: pkg_meta + install_paths
    man_conf.set(k, v)
  endforeach

  foreach section, pages: {
    '5': ['rejmerge.conf'],
    '8': ['rejmerge'],
  }
    foreach page: pages
      name = page + '.' + section
      source = configure_file(
        input: name + '.scd.in',
        output: name + '.scd',
        configuration: man_conf,
      )

      custom_target(
        name,
        input: source,
        output: name,
        command: [scdoc],
        feed: true,
        capture: true,
        install: true,
        install_dir: get_option('mandir') / ('man' + section),
        install_tag: 'man',
      )
    endforeach
  endforeach
endif
