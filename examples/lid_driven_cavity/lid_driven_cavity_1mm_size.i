mu = 0.0008873745
rho = 997.05

bulk_u = 0.05953

# S-A standard coefficients
C_b1 = 0.1355
C_b2 = 0.622
sigma_nu = 0.6667
C_v1 = 7.1
C_w2 = 0.3
C_w3 = 2.0
kappa = 0.41

advected_interp_method = 'upwind'
velocity_interp_method = 'rc'

[Mesh]
  [gen]
    type = GeneratedMeshGenerator
    dim = 2
    xmin = -0.075
    xmax =  0.075
    ymin = -0.075
    ymax =  0.075
    nx = 150
    ny = 150
  []
[]

[Problem]
  fv_bcs_integrity_check = true
  previous_nl_solution_required = true
[]

[GlobalParams]
  rhie_chow_user_object = 'rc'
  two_term_boundary_expansion = false
  kernel_coverage_check = false
[]

[UserObjects]
  [rc]
    type = INSFVRhieChowInterpolator
    u = vel_x
    v = vel_y
    pressure = pressure
  []
[]

[Variables]
  [vel_x]
    type = INSFVVelocityVariable
    initial_condition = 0.0001
  []
  [vel_y]
    type = INSFVVelocityVariable
    initial_condition = 1e-4
  []
  [pressure]
    type = INSFVPressureVariable
  []
  [lambda]
    family = SCALAR
    order = FIRST
  []
  [nu_bar]
    type = INSFVEnergyVariable
    initial_condition = 0.01
  []
[]


[FVKernels]
  [mass]
    type = INSFVMassAdvection
    variable = pressure
    advected_interp_method = ${advected_interp_method}
    velocity_interp_method = ${velocity_interp_method}
    rho = ${rho}
  []
  [mean_zero_pressure]
    type = FVIntegralValueConstraint
    variable = pressure
    lambda = lambda
    # phip0 = 0.0
  []
  [u_advection]
    type = INSFVMomentumAdvection
    variable = vel_x
    advected_interp_method = ${advected_interp_method}
    velocity_interp_method = ${velocity_interp_method}
    rho = ${rho}
    momentum_component = 'x'
  []
  [u_viscosity]
    type = INSFVMomentumDiffusion
    variable = vel_x
    mu = ${mu}
    momentum_component = 'x'
  []
  [u_viscosity_rans]
    type = INSFVMomentumDiffusion
    variable = vel_x
    mu = mu_t
    momentum_component = 'x'
  []
  [u_pressure]
    type = INSFVMomentumPressure
    variable = vel_x
    momentum_component = 'x'
    pressure = pressure
  []

  [v_advection]
    type = INSFVMomentumAdvection
    variable = vel_y
    advected_interp_method = ${advected_interp_method}
    velocity_interp_method = ${velocity_interp_method}
    rho = ${rho}
    momentum_component = 'y'
  []
  [v_viscosity]
    type = INSFVMomentumDiffusion
    variable = vel_y
    mu = ${mu}
    momentum_component = 'y'
  []
  [v_viscosity_rans]
    type = INSFVMomentumDiffusion
    variable = vel_y
    mu = mu_t
    momentum_component = 'y'
  []
  [v_pressure]
    type = INSFVMomentumPressure
    variable = vel_y
    momentum_component = 'y'
    pressure = pressure
  []
  
  [SA_source_sink]
    type = INSFVSAViscositySourceSink
    variable = nu_bar
    u = vel_x
    v = vel_y
    distance = d
    mu = ${mu}
    rho = ${rho}
    Cv1 = ${C_v1}
    kappa = ${kappa}
    Cb1 = ${C_b1}
    Cb2 = ${C_b2}
    sigma_nu = ${sigma_nu}
    Cw3 = ${C_w3}
    Cw2 = ${C_w2}
  []
  [SA_diffusion]
    type = INSFVSAViscosityDiffusion
    variable = nu_bar
    mu_t = mu_t
    rho = ${rho}
    sigma_nu = ${sigma_nu}
  []
  [SA_diffusion_laminar]
    type = INSFVSAViscosityDiffusion
    variable = nu_bar
    mu_t = ${mu}
    rho = ${rho}
    sigma_nu = ${sigma_nu}
  []
  [SA_advection]
    type = INSFVSAViscosityAdvection
    variable = nu_bar
    velocity_interp_method = ${velocity_interp_method}
    advected_interp_method = ${advected_interp_method}
  []
[]

[AuxVariables]
  [mu_t]
    order = CONSTANT
    family = MONOMIAL
    fv = true
    initial_condition = 0.09
  []
  [d]
    type = MooseVariableFVReal
  []
  [wall_yplus]
    type = MooseVariableFVReal
  []
  [wall_shear_stress]
    type = MooseVariableFVReal
  []
[]

[AuxKernels]
  [compute_mu_t]
    type = SpalartAllmarasViscosity
    variable = mu_t
    nu = nu_bar
    rho = ${rho}
    mu = ${mu}
    C_v1 = ${C_v1}
  []
  [compute_distance]
    type = WallDistanceAux
    walls = 'top left bottom right'
    variable = d
    execute_on = 'initial'
  []
  [wall_yplus]
    type = WallFunctionYPlusAux
    variable = wall_yplus
    walls = 'left bottom right'
    u = vel_x
    v = vel_y
    mu = ${mu}
    rho = ${rho}
    execute_on = 'FINAL'
  []
  [wall_shear_stress]
    type = WallFunctionWallShearStressAux
    variable = wall_shear_stress
    walls = 'left bottom right'
    u = vel_x
    v = vel_y
    mu = ${mu}
    rho = ${rho}
    execute_on = 'FINAL'
  []
[]

[FVBCs]
  [top_x]
    type = INSFVInletVelocityBC
    variable = vel_x
    boundary = 'top'
    function = ${bulk_u}
  []
  [no_slip_x]
    type = INSFVNoSlipWallBC
    variable = vel_x
    boundary = 'left bottom right'
    function = 0
  []
  [top_y]
    type = INSFVInletVelocityBC
    variable = vel_y
    boundary = 'top'
    function = 0
  []
  [no_slip_y]
    type = INSFVNoSlipWallBC
    variable = vel_y
    boundary = 'left bottom right'
    function = 0
  []
  [open_SA]
    type = FVDirichletBC
    boundary = 'top'
    variable = nu_bar
    value = 0.
  []
  [wall_SA]
    type = FVDirichletBC
    boundary = 'left bottom right'
    variable = nu_bar
    value = 0
  []
[]

[Executioner]
 type = Steady
 solve_type = 'PJFNK'
 petsc_options_iname = '-pc_type -pc_factor_shift_type -snes_linesearch_damping -ksp_max_it -ksp_rtol -ksp_atol'
 petsc_options_value = 'lu        NONZERO               0.5  1000  1e-7 1e-7'
 # petsc_options_iname = '-ksp_max_it -pc_type -ksp_rtol -ksp_atol'
 # petsc_options_value = '10 lu 1e-6 1e-6'
 # petsc_options_iname = '-pc_type'
 # petsc_options_value = 'lu'
 line_search = 'none'
 nl_rel_tol = 1e-6
 nl_abs_tol = 1e-6
 nl_max_its = 100

 #type = Steady
 #solve_type = 'NEWTON'
 #petsc_options_iname = '-pc_type'
 #petsc_options_value = 'lu '
 #line_search = 'none'
 #nl_rel_tol = 1e-6

 # type = Transient
 # solve_type = 'PJFNK'
 # # petsc_options_iname = '-pc_type'
 # # petsc_options_value = 'lu'
 # petsc_options_iname = '-ksp_max_it -pc_type -ksp_rtol -ksp_atol'
 # petsc_options_value = '100 lu 1e-6 1e-6'
 # automatic_scaling = true
 # line_search = 'none'
 # [TimeStepper]
 #   type = IterationAdaptiveDT
 #   optimal_iterations = 10
 #   dt = 1e-2
 # []
 # nl_abs_tol = 1e-8
 # end_time = 1
[]


[Outputs]
  exodus = true
  execute_on="FINAL"
[]
