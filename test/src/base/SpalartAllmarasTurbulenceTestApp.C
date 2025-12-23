//* This file is part of the MOOSE framework
//* https://mooseframework.inl.gov
//*
//* All rights reserved, see COPYRIGHT for full restrictions
//* https://github.com/idaholab/moose/blob/master/COPYRIGHT
//*
//* Licensed under LGPL 2.1, please see LICENSE for details
//* https://www.gnu.org/licenses/lgpl-2.1.html
#include "SpalartAllmarasTurbulenceTestApp.h"
#include "SpalartAllmarasTurbulenceApp.h"
#include "Moose.h"
#include "AppFactory.h"
#include "MooseSyntax.h"

InputParameters
SpalartAllmarasTurbulenceTestApp::validParams()
{
  InputParameters params = SpalartAllmarasTurbulenceApp::validParams();
  params.set<bool>("use_legacy_material_output") = false;
  params.set<bool>("use_legacy_initial_residual_evaluation_behavior") = false;
  return params;
}

SpalartAllmarasTurbulenceTestApp::SpalartAllmarasTurbulenceTestApp(const InputParameters & parameters) : MooseApp(parameters)
{
  SpalartAllmarasTurbulenceTestApp::registerAll(
      _factory, _action_factory, _syntax, getParam<bool>("allow_test_objects"));
}

SpalartAllmarasTurbulenceTestApp::~SpalartAllmarasTurbulenceTestApp() {}

void
SpalartAllmarasTurbulenceTestApp::registerAll(Factory & f, ActionFactory & af, Syntax & s, bool use_test_objs)
{
  SpalartAllmarasTurbulenceApp::registerAll(f, af, s);
  if (use_test_objs)
  {
    Registry::registerObjectsTo(f, {"SpalartAllmarasTurbulenceTestApp"});
    Registry::registerActionsTo(af, {"SpalartAllmarasTurbulenceTestApp"});
  }
}

void
SpalartAllmarasTurbulenceTestApp::registerApps()
{
  registerApp(SpalartAllmarasTurbulenceApp);
  registerApp(SpalartAllmarasTurbulenceTestApp);
}

/***************************************************************************************************
 *********************** Dynamic Library Entry Points - DO NOT MODIFY ******************************
 **************************************************************************************************/
// External entry point for dynamic application loading
extern "C" void
SpalartAllmarasTurbulenceTestApp__registerAll(Factory & f, ActionFactory & af, Syntax & s)
{
  SpalartAllmarasTurbulenceTestApp::registerAll(f, af, s);
}
extern "C" void
SpalartAllmarasTurbulenceTestApp__registerApps()
{
  SpalartAllmarasTurbulenceTestApp::registerApps();
}
