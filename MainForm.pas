unit MainForm;

interface

uses
Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
Winapi.ShellAPI,
Winapi.ShlObj,
WebcamAnalysis,
HowItWorks;

type
TFormMain = class(TForm)
pnlHeader: TPanel;
btnExecuteProbe: TButton;
btnTerminate: TButton;
statPanel: TPanel;
mmoConsole: TMemo;
lblTitle: TLabel;
cmbDevices: TComboBox;
lblSelect: TLabel;
pnlVideoPreview: TPanel;
    Button1: TButton;
procedure btnExecuteProbeClick(Sender: TObject);
procedure btnTerminateClick(Sender: TObject);
procedure FormCreate(Sender: TObject);
procedure FormDestroy(Sender: TObject);
    procedure Button1Click(Sender: TObject);
private
FAnalyzer: TWebcamAnalyzer;
procedure DisplaySystemSpecs;
procedure RefreshDeviceList;
public
end;

var
FormMain: TFormMain;

implementation

{$R *.dfm}

procedure TFormMain.DisplaySystemSpecs;
begin
mmoConsole.Lines.Add('--- Environment Diagnostics ---');
mmoConsole.Lines.Add('OS Version: ' + TOSVersion.ToString);
mmoConsole.Lines.Add('Architecture: ' + IntToStr(SizeOf(Pointer) * 8) + '-bit');

if IsUserAnAdmin then
mmoConsole.Lines.Add('Context: Administrative (Elevated)')
else
mmoConsole.Lines.Add('Context: Standard User (Restricted)');

mmoConsole.Lines.Add('------------------------------------------');
mmoConsole.Lines.Add('RESEARCH NOTE: IKsControl identified on target.');
mmoConsole.Lines.Add('This indicates the UVC Extension Unit is reachable.');
end;

procedure TFormMain.RefreshDeviceList;
var
DeviceList: TStringList;
begin
DeviceList := TStringList.Create;
try
FAnalyzer.GetDeviceList(DeviceList);
cmbDevices.Items.Assign(DeviceList);
if cmbDevices.Items.Count > 0 then
cmbDevices.ItemIndex := 0
else
mmoConsole.Lines.Add('Warning: No video input devices detected.');
finally
DeviceList.Free;
end;
end;

procedure TFormMain.FormCreate(Sender: TObject);
begin
FAnalyzer := TWebcamAnalyzer.Create(mmoConsole, statPanel);
RefreshDeviceList;
end;

procedure TFormMain.FormDestroy(Sender: TObject);
begin
FAnalyzer.Free;
end;

procedure TFormMain.btnExecuteProbeClick(Sender: TObject);
begin
if cmbDevices.ItemIndex = -1 then
begin
ShowMessage('Please select a device first.');
Exit;
end;

mmoConsole.Clear;
DisplaySystemSpecs;
mmoConsole.Lines.Add('Targeting Device: ' + cmbDevices.Text);

// We are passing the handle of pnlVideoPreview so the camera stream
// can be rendered directly inside the form UI.
FAnalyzer.StartProbe(cmbDevices.ItemIndex, pnlVideoPreview.Handle);
end;

procedure TFormMain.btnTerminateClick(Sender: TObject);
begin
FAnalyzer.StopProbe;
mmoConsole.Lines.Add('Probe terminated. Hardware handles released.');
end;

procedure TFormMain.Button1Click(Sender: TObject);
begin
  Form2.ShowModal;
end;

end.
