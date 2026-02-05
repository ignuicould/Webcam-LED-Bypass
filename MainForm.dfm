object FormMain: TFormMain
  Left = 0
  Top = 0
  Caption = 'Hardware Vulnerability Research - Webcam'
  ClientHeight = 501
  ClientWidth = 1027
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  DesignSize = (
    1027
    501)
  TextHeight = 15
  object lblSelect: TLabel
    Left = 20
    Top = 80
    Width = 108
    Height = 15
    Caption = 'Select Target Device:'
  end
  object pnlHeader: TPanel
    Left = 0
    Top = 0
    Width = 1027
    Height = 65
    Align = alTop
    BevelOuter = bvNone
    Color = 3355443
    ParentBackground = False
    TabOrder = 0
    object lblTitle: TLabel
      Left = 20
      Top = 18
      Width = 299
      Height = 25
      Caption = 'WEBCAM LED BYPASS ANALYZER'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -19
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object Button1: TButton
      Left = 872
      Top = 21
      Width = 131
      Height = 25
      Caption = 'How this works...'
      TabOrder = 0
      OnClick = Button1Click
    end
  end
  object cmbDevices: TComboBox
    Left = 20
    Top = 100
    Width = 315
    Height = 23
    Style = csDropDownList
    TabOrder = 1
  end
  object btnExecuteProbe: TButton
    Left = 20
    Top = 140
    Width = 150
    Height = 45
    Caption = 'START STREAM'
    TabOrder = 2
    OnClick = btnExecuteProbeClick
  end
  object btnTerminate: TButton
    Left = 185
    Top = 140
    Width = 150
    Height = 45
    Caption = 'STOP STREAM'
    TabOrder = 3
    OnClick = btnTerminateClick
  end
  object mmoConsole: TMemo
    Left = 350
    Top = 80
    Width = 669
    Height = 361
    Anchors = [akLeft, akTop, akRight, akBottom]
    Color = clBlack
    Font.Charset = ANSI_CHARSET
    Font.Color = clLime
    Font.Height = -13
    Font.Name = 'Consolas'
    Font.Style = []
    ParentFont = False
    ReadOnly = True
    ScrollBars = ssVertical
    TabOrder = 4
  end
  object pnlVideoPreview: TPanel
    Left = 20
    Top = 200
    Width = 315
    Height = 240
    BevelOuter = bvLowered
    Caption = 'Video Feed Area'
    Color = clBlack
    ParentBackground = False
    TabOrder = 5
  end
  object statPanel: TPanel
    Left = 0
    Top = 461
    Width = 1027
    Height = 40
    Align = alBottom
    Caption = 'System Ready'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 6
  end
end
