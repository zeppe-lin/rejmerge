sh = find_program('sh', required: get_option('tests'))

if sh.found() and get_option('tests').allowed()
  foreach scenario: ['version', 'diff', 'dry-run', 'orphans', 'symlinks', 'empty']
    test(
      'rejmerge - ' + scenario,
      sh,
      args: [files('regression.sh'), rejmerge, install_paths['SHAREDSTATEDIR'],
             pkg_meta['PACKAGE_STRING'], scenario],
    )
  endforeach
endif
