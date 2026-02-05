object Form2: TForm2
  Left = 0
  Top = 0
  Caption = 'Form2'
  ClientHeight = 544
  ClientWidth = 498
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  DesignSize = (
    498
    544)
  TextHeight = 15
  object Memo1: TMemo
    Left = 0
    Top = 24
    Width = 496
    Height = 520
    Anchors = [akLeft, akTop, akRight, akBottom]
    Lines.Strings = (
      'Simple Overview ================================='
      ''
      'WHAT IS THIS?'
      
        '   Most people assume that if their webcam light is off, they ar' +
        'en'#39't being '
      
        '   recorded. However, many cameras have "backdoor" settings in t' +
        'heir '
      
        '   internal hardware (Extension Units) that can be controlled by' +
        ' software.'
      ''
      'THE RISK:'
      
        '   Malware can sometimes bypass your computer'#39's normal security ' +
        'to talk '
      
        '   directly to the camera'#39's brain. If successful, a hacker could' +
        ' turn '
      '   your camera on while forcing the "active" light to stay off, '
      '   effectively spying on you without any visual warning.'
      ''
      'A CRITICAL NOTE ON HARDWARE:'
      
        '   It is important to note that many modern laptops (especially ' +
        'MacBooks '
      
        '   and high-end Windows ultrabooks) use "Hard-Wired" LEDs. In th' +
        'ese '
      
        '   designs, the light is physically part of the camera'#39's power c' +
        'ircuit; '
      
        '   if the sensor gets power, the light MUST turn on. This tool t' +
        'ests for '
      
        '   software-controlled LEDs, which are common in USB webcams and' +
        ' older '
      '   integrated laptop cameras.'
      ''
      'WHAT THIS TOOL DOES:'
      
        '   This analyzer tests your specific camera and Windows version ' +
        'to see '
      
        '   if these "backdoor" paths are open. If the tool says "Environ' +
        'ment '
      '   Secure," it means your system is successfully blocking these '
      '   unauthorized commands.'
      '        '
      'Technical Overview =============================='
      ''
      'PURPOSE:'
      
        '   This tool is designed for hardware-level security auditing of' +
        ' Universal Video '
      
        '   Class (UVC) devices. It specifically investigates whether a c' +
        'amera'#39's firmware '
      
        '   allows "Unauthenticated Extension Unit (XU) Calls," which can' +
        ' be used by '
      
        '   malware to suppress the physical LED recording indicator or m' +
        'anipulate '
      '   internal privacy shutters without user consent.'
      ''
      'HOW IT WORKS:'
      ''
      '   DirectShow Graph Building'
      
        '      The application initializes a COM-based DirectShow Filter ' +
        'Graph. It binds '
      
        '      to the selected hardware'#39's '#39'Video Input Device'#39' category a' +
        'nd renders a '
      '      preview stream to the UI.'
      ''
      '   IKsControl Interface Injection'
      
        '      The core of the research lies in the '#39'IKsControl'#39' interfac' +
        'e. While standard '
      
        '      Windows APIs abstract camera controls (like brightness or ' +
        'zoom), IKsControl '
      
        '      allows the tool to send raw KSPROPERTY requests directly t' +
        'o the hardware'#39's '
      '      driver stack.'
      ''
      '   Topology Enumeration'
      
        '      The tool attempts to query '#39'IKsTopologyInfo'#39'. This reveals' +
        ' the internal '
      
        '      "nodes" of the camera'#39's circuitry. We look for '#39'KSNODE_EXT' +
        'ENSION_UNIT'#39'--the '
      
        '      specific hardware block where manufacturers place custom v' +
        'endor features.'
      ''
      '   Extension Unit (XU) Probing'
      
        '      The analyzer targets specific GUIDs (Globally Unique Ident' +
        'ifiers) known to '
      '      belong to major vendors like:'
      ''
      
        '      Sunplus/ELP (VID_05A3): Often used in generic industrial a' +
        'nd high-speed webcams.'
      
        '      Logitech (VID_046D): Uses proprietary XUs for motorized pa' +
        'n/tilt and LED logic.'
      
        '      Sonix/Genesys: Common controllers in laptop integrated cam' +
        'eras.'
      ''
      '   Brute-Force & Mutation Scanning'
      
        '      Because firmware varies, the tool performs a "Mutation-Bas' +
        'ed Brute-force." '
      
        '      It takes known vendor GUIDs and slightly modifies the byte' +
        ' structure while '
      '      iterating through Property IDs 1-511.'
      ''
      '      A "HIT" means the hardware responded to a custom command.'
      
        '      If a HIT is found, the tool reads the live register data t' +
        'o see if it '
      '      responds to state changes.'
      ''
      'INTERPRETING RESULTS:'
      ''
      '   CONCLUSION: ENVIRONMENT SECURE'
      
        '      This indicates that on this specific OS build and hardware' +
        ' combination, '
      
        '      the driver/firmware is successfully rejecting unauthorized' +
        ' property calls. '
      '      The "Privacy Wall" is intact.'
      ''
      '   CONCLUSION: VULNERABILITY DETECTED'
      
        '      This indicates that the camera firmware has exposed custom' +
        ' registers to '
      
        '      the user-mode application. In a real-world attack scenario' +
        ', these registers '
      
        '      could potentially be written to (SET) to disable the LED d' +
        'uring active '
      '      capture, allowing for silent surveillance.'
      ''
      'NOTE:'
      
        '   This tool is for research and auditing purposes. Always ensur' +
        'e you have '
      
        '   administrative consent before probing hardware on a target en' +
        'vironment.')
    ScrollBars = ssBoth
    TabOrder = 0
  end
end
