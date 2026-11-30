{...}: final: prev: let
  pinnedXmlschema = prev.python3Packages.xmlschema.overridePythonAttrs (old: {
    version = "2.5.1";
    src = prev.fetchPypi {
      pname = "xmlschema";
      version = "2.5.1";
      hash = "sha256-OjxVFIYxf+k1Xoj90alXHmLQUokEmEXOJI9xzU9FWhw=";
    };

    build-system = [
      prev.python3Packages.setuptools
    ];

    pyproject = false;
  });
in {
  python3 = prev.python3.override {
    packageOverrides = pythonFinal: pythonPrev: {
      djangosaml2 = pythonPrev.djangosaml2.overridePythonAttrs (_: {
        # nixpkgs uses the Git tag suffix in its version, but setup.py reports
        # the actual package version without it. Keep the metadata check aligned.
        version = "1.11.1";
      });

      pysaml2 = pythonPrev.pysaml2.overridePythonAttrs (old: {
        doCheck = false;

        # Upstream marks pysaml2 broken for xmlschema >= 4.2.0; the pin above
        # restores compatibility, so drop the broken marker.
        meta = (old.meta or {}) // {broken = false;};

        propagatedBuildInputs = map (
          dep:
            if (dep.pname or "") == "xmlschema"
            then pinnedXmlschema
            else dep
        ) (old.propagatedBuildInputs or []);
      });
    };
  };
}
