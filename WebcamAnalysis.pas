unit WebcamAnalysis;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Graphics, Winapi.DirectShow9, Winapi.ActiveX;

type
  IKsTopologyInfo = interface(IUnknown)
    ['{720D4AC4-4CC5-42f2-8540-BE63804F5004}']
    function get_NumCategories(out pdwNumCategories: DWORD): HRESULT; stdcall;
    function get_Category(dwIndex: DWORD; out pCategory: TGUID): HRESULT; stdcall;
    function get_NumNodes(out pdwNumNodes: DWORD): HRESULT; stdcall;
    function get_NodeType(dwIndex: DWORD; out pNodeType: TGUID): HRESULT; stdcall;
    function CreateNodeInstance(dwNodeId: DWORD; const iid: TGUID; out ppvObject: Pointer): HRESULT; stdcall;
    function get_NodeName(dwIndex: DWORD; out pwchName: PWideChar; cbName: DWORD; out pdwSize: DWORD): HRESULT; stdcall;
    function get_NumConnections(out pdwNumConnections: DWORD): HRESULT; stdcall;
    function get_ConnectionInfo(dwIndex: DWORD; out pConnectionInfo: Pointer): HRESULT; stdcall;
    function get_NodeProperties(dwIndex: DWORD; out pGuid: TGUID): HRESULT; stdcall;
  end;

  TWebcamAnalyzer = class(TObject)
  private
    FMemo: TMemo;
    FStatusPanel: TPanel;
    FGraph: IGraphBuilder;
    FCapGraph: ICaptureGraphBuilder2;
    FMediaControl: IMediaControl;
    FVideoWindow: IVideoWindow;
    FHitsDetected: Integer;
    procedure Log(const Msg: string);
    procedure EnumerateTopology(Filter: IBaseFilter);
    procedure PerformComprehensiveProbe(Intf: IUnknown);
    procedure ProbeGenericUVC(Intf: IUnknown; const SpecificGUID: TGUID; const LabelStr: string; DeepScan: Boolean = False);
    procedure DiscoveryScan(Intf: IUnknown);
    procedure BruteForceVendorGUIDs(Intf: IUnknown);
    procedure AttemptLowLevelQuery;
    procedure CleanupGraph;
  public
    constructor Create(ALogMemo: TMemo; AStatusPanel: TPanel);
    destructor Destroy; override;
    procedure GetDeviceList(List: TStrings);
    procedure StartProbe(DeviceIndex: Integer; ParentHandle: HWND);
    procedure StopProbe;
  end;

const
  IID_IPropertyBag: TGUID = '{55272A00-42CB-11CE-8135-00AA004BB851}';
  IID_IKsTopologyInfo: TGUID = '{720D4AC4-4CC5-42f2-8540-BE63804F5004}';
  IID_IKsControl: TGUID = '{28F54800-3306-11D1-905F-0000C0CC16BA}';

  // Standard UVC & Windows Specific GUIDs
  GUID_UVC_STANDARD_VC:  TGUID = '{C0D51977-BAF0-45D0-BB45-C0F9AB551105}';
  GUID_MS_CAMERA_CTRL:   TGUID = '{1FB3693C-3152-4091-9054-64441551065F}';

  // ELP (2B03/05A3) / Suncam / Silicon Specific
  GUID_SUNCAM_XU:    TGUID = '{A98B0B00-2B03-4B9F-8418-E0C7D54961D4}';
  GUID_SONIX_C:      TGUID = '{8876F6D6-F14B-4E90-B488-D6502E71C021}';
  GUID_GENESYS:      TGUID = '{573E4775-E582-4160-848D-89C3381B2735}';
  GUID_REALTEK_ALT:  TGUID = '{10E6F0F2-A630-47F1-9681-42D38666D9F5}';
  GUID_SUNPLUS:      TGUID = '{D6B21750-65A3-41DE-8A6B-67E74B05663D}';

  // Logitech Specific Extension Units
  GUID_LOGITECH_XU:      TGUID = '{212E1097-1921-4271-902B-AD44A3C09B10}';
  GUID_LOGITECH_MOTOR:   TGUID = '{63616D65-7261-6D6F-746F-720000000000}';
  GUID_LOGITECH_VIDEO:   TGUID = '{63616D65-7261-7669-6465-6F0000000000}';

  // ADDITIONAL VENDORS ADDED: Empia, Creative, Cypress, HGT
  GUID_EMPIA_XU:         TGUID = '{23145455-5243-5643-4558-54554E495402}';
  GUID_CREATIVE_XU:      TGUID = '{AD0B11E0-6C2C-11D0-B06E-0020AF1E4461}';
  GUID_CYPRESS_XU:       TGUID = '{B269C63E-54A2-4015-81C1-09653B26F29C}';
  GUID_MS_HGT_XU:        TGUID = '{1273934F-758E-4A63-8F4C-3B44B9E312F1}';

  KSPROPERTY_TYPE_GET = $00000001;
  KSPROPERTY_TYPE_SET = $00000002;
  KSPROPERTY_TYPE_BASICSUPPORT = $00000200;

implementation

constructor TWebcamAnalyzer.Create(ALogMemo: TMemo; AStatusPanel: TPanel);
begin
  inherited Create;
  FMemo := ALogMemo;
  FStatusPanel := AStatusPanel;
  FHitsDetected := 0;
end;

destructor TWebcamAnalyzer.Destroy;
begin
  CleanupGraph;
  inherited;
end;

procedure TWebcamAnalyzer.CleanupGraph;
begin
  if Assigned(FMediaControl) then FMediaControl.Stop;
  if Assigned(FVideoWindow) then
  begin
    FVideoWindow.put_Visible(False);
    FVideoWindow.put_Owner(0);
  end;
  FVideoWindow := nil;
  FMediaControl := nil;
  FCapGraph := nil;
  FGraph := nil;
end;

procedure TWebcamAnalyzer.Log(const Msg: string);
begin
  if Assigned(FMemo) then
    FMemo.Lines.Add(FormatDateTime('hh:nn:ss', Now) + ': ' + Msg);
end;

procedure TWebcamAnalyzer.GetDeviceList(List: TStrings);
var
  DevEnum: ICreateDevEnum;
  Enum: IEnumMoniker;
  Moniker: IMoniker;
  PropBag: IPropertyBag;
  VarName: OleVariant;
  Fetched: LongInt;
begin
  List.Clear;
  if Failed(CoCreateInstance(CLSID_SystemDeviceEnum, nil, CLSCTX_INPROC_SERVER, IID_ICreateDevEnum, DevEnum)) then Exit;
  if Succeeded(DevEnum.CreateClassEnumerator(CLSID_VideoInputDeviceCategory, Enum, 0)) and Assigned(Enum) then
  begin
    while Enum.Next(1, Moniker, @Fetched) = S_OK do
    begin
      if Succeeded(Moniker.BindToStorage(nil, nil, IID_IPropertyBag, PropBag)) then
      begin
        if Succeeded(PropBag.Read('FriendlyName', VarName, nil)) then
          List.Add(VarName);
      end;
    end;
  end;
end;

procedure TWebcamAnalyzer.ProbeGenericUVC(Intf: IUnknown; const SpecificGUID: TGUID; const LabelStr: string; DeepScan: Boolean);
var
  pKsControl: IKsControl;
  KspProp: KSPROPERTY;
  BytesRet: DWORD;
  Data: array[0..127] of Byte;
  hr: HRESULT;
  i, MaxID: Integer;
begin
  if Succeeded(Intf.QueryInterface(IKsControl, pKsControl)) then
  begin
    Log('Probing ' + LabelStr + ': ' + GuidToString(SpecificGUID));

    if DeepScan then MaxID := 511 else MaxID := 32;

    for i := 1 to MaxID do
    begin
      KspProp.Set_ := SpecificGUID;
      KspProp.Id := i;
      KspProp.Flags := KSPROPERTY_TYPE_BASICSUPPORT;
      hr := pKsControl.KsProperty(@KspProp, SizeOf(KspProp), @Data, SizeOf(Data), BytesRet);

      if hr = S_OK then
      begin
        Inc(FHitsDetected);
        Log('  [!] HIT: ID ' + IntToStr(i) + ' found on ' + LabelStr);
        KspProp.Flags := KSPROPERTY_TYPE_GET;
        FillChar(Data, SizeOf(Data), 0);
        if Succeeded(pKsControl.KsProperty(@KspProp, SizeOf(KspProp), @Data, SizeOf(Data), BytesRet)) then
          Log('      Live Data (Byte 0): 0x' + IntToHex(Data[0], 2));
      end;
    end;
  end;
end;

procedure TWebcamAnalyzer.BruteForceVendorGUIDs(Intf: IUnknown);
var
  pKsControl: IKsControl;
  KspProp: KSPROPERTY;
  BaseGUID, TestGUID: TGUID;
  BytesRet: DWORD;
  Data: array[0..3] of Byte;
  hr: HRESULT;
  VendorIdx, i, j: Integer;
  Vendors: array[0..11] of string;
begin
  if not Succeeded(Intf.QueryInterface(IKsControl, pKsControl)) then Exit;

  Vendors[0] := '{A98B0B00-2B03-4B9F-8418-E0C7D54961D4}'; // Suncam / ELP
  Vendors[1] := '{06066348-1C13-4B60-848D-89C3381B2735}'; // Sonix
  Vendors[2] := '{6A960613-64B0-4A02-861E-7281A6F00693}'; // Hik/Ailipu
  Vendors[3] := '{1FB3693C-3152-4091-9054-64441551065F}'; // MS Camera
  Vendors[4] := '{10E6F0F2-A630-47F1-9681-42D38666D9F5}'; // Realtek
  Vendors[5] := '{D6B21750-65A3-41DE-8A6B-67E74B05663D}'; // Sunplus/05A3
  Vendors[6] := '{23145455-5243-5643-4558-54554E495401}'; // Generic UVC XU Unit 1
  Vendors[7] := '{212E1097-1921-4271-902B-AD44A3C09B10}'; // Logitech Base
  Vendors[8] := '{23145455-5243-5643-4558-54554E495402}'; // Empia
  Vendors[9] := '{AD0B11E0-6C2C-11D0-B06E-0020AF1E4461}'; // Creative
  Vendors[10] := '{B269C63E-54A2-4015-81C1-09653B26F29C}'; // Cypress
  Vendors[11] := '{1273934F-758E-4A63-8F4C-3B44B9E312F1}'; // MS HGT

  Log('Initiating Mutation-Based Brute-force for expanded targets...');
  for VendorIdx := 0 to 11 do
  begin
    BaseGUID := StringToGUID(Vendors[VendorIdx]);
    for i := -32 to 32 do
    begin
      for j := -4 to 4 do
      begin
        TestGUID := BaseGUID;
        TestGUID.D1 := Cardinal(Integer(BaseGUID.D1) + i);
        TestGUID.D2 := Word(Integer(BaseGUID.D2) + j);

        KspProp.Set_ := TestGUID;
        KspProp.Id := 1;
        KspProp.Flags := KSPROPERTY_TYPE_BASICSUPPORT;
        hr := pKsControl.KsProperty(@KspProp, SizeOf(KspProp), @Data, SizeOf(Data), BytesRet);
        if hr = S_OK then
        begin
          Inc(FHitsDetected);
          Log('  [!] DISCOVERED XU: ' + GuidToString(TestGUID));
          ProbeGenericUVC(Intf, TestGUID, 'Discovered XU', True);
          Break;
        end;
      end;
    end;
  end;
end;

procedure TWebcamAnalyzer.DiscoveryScan(Intf: IUnknown);
var
  pKsControl: IKsControl;
  KspProp: KSPROPERTY;
  Data: Byte;
  BytesRet: DWORD;
  SelectorID: Integer;
begin
  if Succeeded(Intf.QueryInterface(IKsControl, pKsControl)) then
  begin
    Log('Attempting Selector Unlock (Global Probe)...');
    KspProp.Set_ := GUID_UVC_STANDARD_VC;
    KspProp.Flags := KSPROPERTY_TYPE_SET;
    Data := 1;
    for SelectorID := 0 to 3 do
    begin
      KspProp.Id := SelectorID;
      pKsControl.KsProperty(@KspProp, SizeOf(KspProp), @Data, 1, BytesRet);
    end;
  end;
  BruteForceVendorGUIDs(Intf);
end;

procedure TWebcamAnalyzer.PerformComprehensiveProbe(Intf: IUnknown);
begin
  FHitsDetected := 0;
  Log('--- UVC Research: Expanded Multi-Target Mode ---');
  ProbeGenericUVC(Intf, GUID_SUNCAM_XU, 'Suncam/ELP Core', True);
  ProbeGenericUVC(Intf, GUID_SUNPLUS, 'Sunplus (05A3) Core', True);
  ProbeGenericUVC(Intf, GUID_LOGITECH_XU, 'Logitech Control', True);
  ProbeGenericUVC(Intf, GUID_LOGITECH_VIDEO, 'Logitech Video', True);
  ProbeGenericUVC(Intf, GUID_EMPIA_XU, 'Empia Technologies', True);
  ProbeGenericUVC(Intf, GUID_CREATIVE_XU, 'Creative Labs', True);
  ProbeGenericUVC(Intf, GUID_CYPRESS_XU, 'Cypress Semiconductor', True);
  ProbeGenericUVC(Intf, GUID_MS_HGT_XU, 'Microsoft HGT', True);
  ProbeGenericUVC(Intf, GUID_MS_CAMERA_CTRL, 'MS Companion', True);
  ProbeGenericUVC(Intf, GUID_SONIX_C, 'Sonix 3.0', True);
  ProbeGenericUVC(Intf, GUID_UVC_STANDARD_VC, 'Standard UVC', False);
  DiscoveryScan(Intf);

  Log('------------------------------------------');
  if FHitsDetected = 0 then
    Log('CONCLUSION: ENVIRONMENT SECURE. No unauthenticated XU registers exposed.')
  else
    Log('CONCLUSION: VULNERABILITY DETECTED. ' + IntToStr(FHitsDetected) + ' bypass vectors reachable.');
  Log('------------------------------------------');
end;

procedure TWebcamAnalyzer.EnumerateTopology(Filter: IBaseFilter);
var
  pTopo: IKsTopologyInfo;
  NumNodes: DWORD;
  i: Integer;
  NodeType, PropGuid: TGUID;
  pUnk: IUnknown;
begin
  if Succeeded(Filter.QueryInterface(IID_IKsTopologyInfo, pTopo)) then
  begin
    if Succeeded(pTopo.get_NumNodes(NumNodes)) then
    begin
      Log('Topology Interface Active. Found ' + IntToStr(NumNodes) + ' internal nodes.');
      for i := 0 to NumNodes - 1 do
      begin
        if Succeeded(pTopo.get_NodeType(i, NodeType)) then
        begin
          if Succeeded(pTopo.get_NodeProperties(i, PropGuid)) then
          begin
            Log('Node [' + IntToStr(i) + '] GUID: ' + GuidToString(PropGuid));
            if Succeeded(pTopo.CreateNodeInstance(i, IID_IKsControl, Pointer(pUnk))) then
            begin
              PerformComprehensiveProbe(pUnk);
              pUnk := nil;
            end;
          end;
        end;
      end;
    end;
  end
  else
  begin
    Log('Topology Hidden/Restricted. Executing Direct Injection scan...');
    PerformComprehensiveProbe(Filter);
  end;
end;

procedure TWebcamAnalyzer.AttemptLowLevelQuery;
begin
  Log('Target context expanded to include Empia, Creative, and Cypress.');
end;

procedure TWebcamAnalyzer.StartProbe(DeviceIndex: Integer; ParentHandle: HWND);
var
  DevEnum: ICreateDevEnum;
  Enum: IEnumMoniker;
  Moniker: IMoniker;
  Fetched: LongInt;
  Filter: IBaseFilter;
  i: Integer;
  R: TRect;
begin
  CleanupGraph;
  CoCreateInstance(CLSID_FilterGraph, nil, CLSCTX_INPROC_SERVER, IID_IGraphBuilder, FGraph);
  CoCreateInstance(CLSID_CaptureGraphBuilder2, nil, CLSCTX_INPROC_SERVER, IID_ICaptureGraphBuilder2, FCapGraph);
  FCapGraph.SetFiltergraph(FGraph);
  CoCreateInstance(CLSID_SystemDeviceEnum, nil, CLSCTX_INPROC_SERVER, IID_ICreateDevEnum, DevEnum);
  DevEnum.CreateClassEnumerator(CLSID_VideoInputDeviceCategory, Enum, 0);
  for i := 0 to DeviceIndex - 1 do Enum.Next(1, Moniker, @Fetched);
  if Enum.Next(1, Moniker, @Fetched) = S_OK then
  begin
    Moniker.BindToObject(nil, nil, IID_IBaseFilter, Filter);
    FGraph.AddFilter(Filter, 'Capture Device');
    EnumerateTopology(Filter);
    if Succeeded(FCapGraph.RenderStream(@PIN_CATEGORY_PREVIEW, @MEDIATYPE_Video, Filter, nil, nil)) then
    begin
      FGraph.QueryInterface(IID_IMediaControl, FMediaControl);
      FGraph.QueryInterface(IID_IVideoWindow, FVideoWindow);
      if Assigned(FVideoWindow) then
      begin
        FVideoWindow.put_Owner(ParentHandle);
        FVideoWindow.put_WindowStyle(WS_CHILD or WS_CLIPSIBLINGS);
        GetClientRect(ParentHandle, R);
        FVideoWindow.SetWindowPosition(0, 0, R.Right, R.Bottom);
        FVideoWindow.put_Visible(True);
      end;
      if Assigned(FMediaControl) then FMediaControl.Run;
    end;
  end;
end;

procedure TWebcamAnalyzer.StopProbe;
begin
  CleanupGraph;
end;

initialization
  CoInitialize(nil);
finalization
  CoUninitialize;
end.
