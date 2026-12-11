foreach t : ['syntax', 'nixfmt']
  test(
    t,
    bash,
    args: files(t + '.sh'),
    env: test_env,
    suite: 'nix',
  )
endforeach
