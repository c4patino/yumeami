{channels, ...}: final: prev: {
  harlequin =
    (channels.nixpkgs-unstable.harlequin.override {
      withPostgresAdapter = true;
      withOdbcAdapter = false;
      withBigQueryAdapter = false;
    })
    .overridePythonAttrs (old: {
      # NOTE: Harlequin 2.17.0 has a failing timeout cleanup test in nixpkgs' check
      # environment. Keep the remaining upstream tests enabled.
      disabledTests =
        (old.disabledTests or [])
        ++ [
          "test_a_timed_out_run_closes_its_connection_once_the_work_stopped"
        ];
    });
}
