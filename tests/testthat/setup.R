# Nothing here touches the user's own saved files.
withr::local_options(
  aemo.cache_dir = withr::local_tempdir(.local_envir = teardown_env()),
  aemo.throttle_delay = 0.01, .local_envir = teardown_env())
