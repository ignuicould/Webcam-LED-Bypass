program webcamtestusb;

uses
  Vcl.Forms,
  MainForm in 'MainForm.pas' {Form1},
  WebcamAnalysis in 'WebcamAnalysis.pas',
  HowItWorks in 'HowItWorks.pas' {Form2};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TFormMain, FormMain);
  Application.CreateForm(TForm2, Form2);
  Application.Run;
end.
