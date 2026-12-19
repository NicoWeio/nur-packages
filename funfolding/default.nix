{
  lib,
  buildPythonPackage,
  fetchPypi,
  python,
  setuptools,
  corner,
  emcee,
  matplotlib,
  numpy,
  scikit-learn,
  scipy,
  pytestCheckHook,
}:

buildPythonPackage rec {
  pname = "funfolding";
  version = "0.3.0";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-RaK5H+6NRs0qc3nbJh1W3RtBa/917tzUcf99YM0WxWY=";
  };

  patches = [
    ./optional-pymc3.patch
    ./scikit-learn-adaboost.patch
  ];

  build-system = [ setuptools ];

  dependencies = [
    corner
    emcee
    matplotlib
    numpy
    scikit-learn
    scipy
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [
    "funfolding.binning"
    "funfolding.solution"
  ];

  postCheck = ''
    (
      cd "$out"
      export PYTHONPATH="$out/${python.sitePackages}''${PYTHONPATH:+:$PYTHONPATH}"
      ${python.interpreter} - <<'PYTHON'
    import numpy as np
    from funfolding.model import LinearModel
    from funfolding.solution import StandardLLH, SVDSolution

    model = LinearModel()
    model.initialize([0, 0, 1, 1], [0, 0, 1, 1])
    solver = SVDSolution()
    solver.initialize(model, np.array([4.0, 9.0]))
    spectrum, _ = solver.fit()
    np.testing.assert_allclose(spectrum, [4.0, 9.0])

    try:
        StandardLLH().create_pymc_model()
    except ImportError as exc:
        assert "optional PyMC3 and Theano backend" in str(exc)
    else:
        raise AssertionError("Expected the optional backend to be unavailable")
    PYTHON
    )
  '';

  meta = {
    description = "Spectral unfolding with likelihood-based solvers and decision-tree binning";
    homepage = "https://github.com/tudo-astroparticlephysics/funfolding";
    license = lib.licenses.mit;
  };
}
