#include "SpalartAllmarasTurbulenceApp.h"
#include "Moose.h"
#include "AppFactory.h"
#include "ModulesApp.h"
#include "MooseSyntax.h"

InputParameters
SpalartAllmarasTurbulenceApp::validParams()
{
  InputParameters params = MooseApp::validParams();
  params.set<bool>("use_legacy_material_output") = false;
  params.set<bool>("use_legacy_initial_residual_evaluation_behavior") = false;
  return params;
}

SpalartAllmarasTurbulenceApp::SpalartAllmarasTurbulenceApp(const InputParameters & parameters) : MooseApp(parameters)
{
  SpalartAllmarasTurbulenceApp::registerAll(_factory, _action_factory, _syntax);
}

SpalartAllmarasTurbulenceApp::~SpalartAllmarasTurbulenceApp() {}

void
SpalartAllmarasTurbulenceApp::registerAll(Factory & f, ActionFactory & af, Syntax & syntax)
{
  ModulesApp::registerAllObjects<SpalartAllmarasTurbulenceApp>(f, af, syntax);
  Registry::registerObjectsTo(f, {"SpalartAllmarasTurbulenceApp"});
  Registry::registerActionsTo(af, {"SpalartAllmarasTurbulenceApp"});

  /* register custom execute flags, action syntax, etc. here */
}

void
SpalartAllmarasTurbulenceApp::registerApps()
{
  registerApp(SpalartAllmarasTurbulenceApp);
}

/***************************************************************************************************
 *********************** Dynamic Library Entry Points - DO NOT MODIFY ******************************
 **************************************************************************************************/
extern "C" void
SpalartAllmarasTurbulenceApp__registerAll(Factory & f, ActionFactory & af, Syntax & s)
{
  SpalartAllmarasTurbulenceApp::registerAll(f, af, s);
}
extern "C" void
SpalartAllmarasTurbulenceApp__registerApps()
{
  SpalartAllmarasTurbulenceApp::registerApps();
}
