{ Copyright (c) 2026 beat-parkinsons contributors. All rights reserved. }
program ConfidenceTests;

{$mode delphi}
{$H+}

uses
  SysUtils, foodexperiment.confidence;

const
  CMaybeVerdicts: array[0..1] of String = ('Maybe True', 'Maybe False');
  CDefinitiveVerdicts: array[0..1] of String = ('True', 'False');

procedure Check(ACondition: Boolean; const ALabel: String);
begin
  if not ACondition then
    raise Exception.Create(ALabel);
end;

procedure CheckAccepted(const AText, AVerdict: String; AExpected: Currency);
begin
  Check(ReadReviewConfidence(AText, AVerdict, 'test') = AExpected,
    'Expected ' + AText + ' to be accepted for ' + AVerdict);
end;

procedure CheckRejected(const AText, AVerdict: String);
var
  LRejected: Boolean;
begin
  LRejected := False;
  try
    ReadReviewConfidence(AText, AVerdict, 'test');
  except
    on EConvertError do LRejected := True;
  end;
  Check(LRejected, 'Expected ' + AText + ' to be rejected for ' + AVerdict);
end;

procedure CheckSyntaxRejected(const AText: String);
var
  LRejected: Boolean;
begin
  LRejected := False;
  try
    ReadReviewConfidence(AText, 'Maybe True', 'test');
  except
    on E: EConvertError do
      LRejected := E.Message = 'Invalid confidence decimal for test';
  end;
  Check(LRejected, 'Expected a syntax rejection for ' + AText);
end;

var
  LOriginalFormat: TFormatSettings;
  LVerdict: String;
begin
  CheckAccepted('50', 'Unknown', 50);
  CheckRejected('49.9999', 'Unknown');
  CheckRejected('50.0001', 'Unknown');
  for LVerdict in CMaybeVerdicts do
  begin
    CheckRejected('49.9999', LVerdict);
    CheckRejected('50', LVerdict);
    CheckAccepted('50.0001', LVerdict, 50.0001);
    CheckAccepted('50.005', LVerdict, 50.005);
    CheckAccepted('59.9999', LVerdict, 59.9999);
    CheckRejected('60', LVerdict);
    CheckRejected('60.0001', LVerdict);
  end;
  for LVerdict in CDefinitiveVerdicts do
  begin
    CheckRejected('59.9999', LVerdict);
    CheckAccepted('60', LVerdict, 60);
    CheckAccepted('60.0001', LVerdict, 60.0001);
    CheckAccepted('100', LVerdict, 100);
    CheckRejected('100.0001', LVerdict);
  end;
  CheckSyntaxRejected('');
  CheckSyntaxRejected('+55');
  CheckSyntaxRejected('-1');
  CheckSyntaxRejected('.5');
  CheckSyntaxRejected('55.');
  CheckSyntaxRejected('55..5');
  CheckSyntaxRejected('50.00501');
  CheckSyntaxRejected('5.5e1');
  CheckSyntaxRejected('50,5');
  CheckRejected('50', 'invalid');

  LOriginalFormat := DefaultFormatSettings;
  try
    DefaultFormatSettings.DecimalSeparator := ',';
    DefaultFormatSettings.ThousandSeparator := '.';
    CheckAccepted('50.005', 'Maybe True', 50.005);
    CheckAccepted('59.9999', 'Maybe False', 59.9999);
    CheckSyntaxRejected('50,5');
    Check(ReviewConfidenceText(50.005) = '50.005',
      'Confidence formatting must use the canonical decimal separator.');
    Check(ReviewConfidenceText(59.9999) = '59.9999',
      'Confidence formatting must preserve four decimal places.');
  finally
    DefaultFormatSettings := LOriginalFormat;
  end;
  Check(ReviewConfidenceText(60) = '60',
    'Confidence formatting must not add a decimal to whole numbers.');
  WriteLn('Confidence decimal boundary tests passed.');
end.
