//* This file is part of the MOOSE framework
//* https://www.mooseframework.org
//*
//* All rights reserved, see COPYRIGHT for full restrictions
//* https://github.com/idaholab/moose/blob/master/COPYRIGHT
//*
//* Licensed under LGPL 2.1, please see LICENSE for details
//* https://www.gnu.org/licenses/lgpl-2.1.html

#include "SpalartAllmarasViscosity.h"
#include "MooseMesh.h"
#include "NS.h"
#include "NavierStokesMethods.h"

registerMooseObject("SpalartAllmarasTurbulenceApp", SpalartAllmarasViscosity);

InputParameters
SpalartAllmarasViscosity::validParams()
{
  InputParameters params = AuxKernel::validParams();

  params.addClassDescription(
      "Computes the turbulent viscosity according to Spalart-Allmaras model.");
  params.addRequiredParam<MooseFunctorName>("nu", "Splart-Allmaras viscosity");
  params.addRequiredParam<MooseFunctorName>(NS::density, "fluid density");
  params.addRequiredParam<MooseFunctorName>("mu", "fluid dynamic viscosity");
  params.addRequiredParam<MooseFunctorName>("C_v1", "Closure constant");

  return params;
}

SpalartAllmarasViscosity::SpalartAllmarasViscosity(const InputParameters & params)
  : AuxKernel(params),
    _nu(getFunctor<ADReal>("nu")),
    _rho(getFunctor<ADReal>(NS::density)),
    _mu(getFunctor<ADReal>("mu")),
    _C_v1(getFunctor<ADReal>("C_v1"))
{
}

Real
SpalartAllmarasViscosity::computeValue()
{
  Real cv1 = _C_v1(makeElemArg(_current_elem), determineState()).value();
  Real xi = _nu(makeElemArg(_current_elem), determineState()).value() /
            (_mu(makeElemArg(_current_elem), determineState()) /
             _rho(makeElemArg(_current_elem), determineState()))
                .value();
  Real fv1 = Utility::pow<3>(xi) / (Utility::pow<3>(xi) + Utility::pow<3>(cv1));
  Real mut = 0.;
  mut = (_rho(makeElemArg(_current_elem), determineState()) *
         _nu(makeElemArg(_current_elem), determineState()))
            .value() *
        fv1;

  mut = std::max(mut, 1e-10);
  // if (_current_elem->id() == 3496)
  // {
  //   std::cout << _current_elem->id() << "\tcount = "<< count
  //             << "\tmut = " << mut
  //             << "\tnu_bar = " << _nu(makeElemArg(_current_elem), determineState()).value()
  //             << std::endl;
  //   count++;
  // }

  return (mut);
}
