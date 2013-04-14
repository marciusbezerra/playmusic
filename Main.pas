unit Main;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, JvListBox, JvPlaylist, StdCtrls, JvExStdCtrls, JvDriveCtrls,
  JvCombobox, MPlayer, JvComponent, JvSoundControl, JvSimScope,
  JvSimIndicator, JvExControls, JvSimPID, FileCtrl, JvExExtCtrls, JvSplit,
  ExtCtrls, JvSplitter, Buttons, JvSpecialProgress, JvBehaviorLabel,
  JvScrollText, JvxSlider, Jpeg, Menus, JvMenus;

type
  TfmMain = class(TForm)
    Panel1: TPanel;
    JvDriveCombo1: TJvDriveCombo;
    Dir: TJvDirectoryListBox;
    fArqs: TJvFileListBox;
    Label1: TLabel;
    bAdd: TButton;
    pTop: TPanel;
    Panel3: TPanel;
    lst: TJvPlaylist;
    Sc: TJvSoundControl;
    Panel4: TPanel;
    Play: TMediaPlayer;
    Pl: TSpeedButton;
    Pa: TSpeedButton;
    St: TSpeedButton;
    Pr: TSpeedButton;
    Ne: TSpeedButton;
    Timer1: TTimer;
    pb: TJvSpecialProgress;
    lbMusic: TJvScrollText;
    bRemover: TButton;
    bCima: TSpeedButton;
    bBaixo: TSpeedButton;
    bProtecao: TSpeedButton;
    V: TJvxSlider;
    Label2: TLabel;
    pTempo: TPanel;
    JvPopupMenu1: TJvPopupMenu;
    Excluirarquivododisco1: TMenuItem;
    procedure bAddClick(Sender: TObject);
    procedure lstDblClick(Sender: TObject);
    procedure fArqsDblClick(Sender: TObject);
    procedure PlClick(Sender: TObject);
    procedure PaClick(Sender: TObject);
    procedure StClick(Sender: TObject);
    procedure PrClick(Sender: TObject);
    procedure NeClick(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure bRemoverClick(Sender: TObject);
    procedure bCimaClick(Sender: TObject);
    procedure bBaixoClick(Sender: TObject);
    procedure bProtecaoClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure VChange(Sender: TObject);
    procedure Excluirarquivododisco1Click(Sender: TObject);
  private
    PodeAvancar: Boolean;
    procedure PlaySelecionado(Indice: Integer);
    function PegaTempo(Segundos: Integer): String;
  public
    { Public declarations }
  end;

var
  fmMain: TfmMain;

implementation

uses NomeMusica, StrUtils;

{$R *.dfm}

procedure TfmMain.bAddClick(Sender: TObject);
var
  i: integer;
begin
  for i := 0 to fArqs.Items.Count - 1 do begin
    if  fArqs.Selected[i] then
      lst.Items.Add(AnsiUpperCase(fArqs.Directory + '\' + fArqs.Items[i]));
  end;
end;

procedure TfmMain.PlaySelecionado(Indice: Integer);
begin
  if lst.ItemIndex = -1 then exit;
  if lst.Items.Count = 0 then exit;
  if (Indice + 1) > lst.Items.Count then
    Indice := 0;
  if not lst.Selected[Indice] then
    lst.Selected[Indice] := True;
  with Play do begin
    Close;
    pb.Position := 0;
    FileName := lst.Items[Indice];
    Open;
    Play;
    PodeAvancar := True;
    lbMusic.Items.Text := ExtractFileName(ChangeFileExt(FileName, '')) +
      ' [' + LeftStr(PegaTempo(Length), 5) + ']';
    lbMusic.Active := True;
    if Assigned(fmNomeMusica) then
      fmNomeMusica.lbMusica.Caption :=
        ExtractFileName(ChangeFileExt(FileName, ''));
  end;
end;

procedure TfmMain.lstDblClick(Sender: TObject);
begin
  PlaySelecionado(lst.ItemIndex);
end;

procedure TfmMain.fArqsDblClick(Sender: TObject);
begin
  bAddClick(Sender);
end;

procedure TfmMain.PlClick(Sender: TObject);
begin
  PlaySelecionado(lst.ItemIndex);
end;

procedure TfmMain.PaClick(Sender: TObject);
begin
  Play.Pause;
end;

procedure TfmMain.StClick(Sender: TObject);
begin
  PodeAvancar := False;
  Play.Stop;
  pb.Position := 0;
end;

procedure TfmMain.PrClick(Sender: TObject);
begin
  PlaySelecionado(lst.ItemIndex - 1);
end;

procedure TfmMain.NeClick(Sender: TObject);
begin
  PlaySelecionado(lst.ItemIndex + 1);
end;

procedure TfmMain.Timer1Timer(Sender: TObject);
begin
  if (Play.Mode = mpPlaying) then begin
    if pb.Position > Play.Length then
      pb.Position := 0;
    pb.Maximum := Play.Length;
    pb.Position := Play.Position;
    pTempo.Caption := PegaTempo(Play.Position) + '/' + PegaTempo(Play.Length);
  end;
  if (Play.Mode = mpStopped) then begin
    lbMusic.Active := False;
    lbMusic.Items.Text := '';
    if PodeAvancar then
      PlaySelecionado(lst.ItemIndex + 1);
  end;
end;

procedure TfmMain.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  Play.Close;
end;

procedure TfmMain.bRemoverClick(Sender: TObject);
begin
  if lst.ItemIndex <> -1 then
    lst.Items.Delete(lst.ItemIndex);
end;

procedure TfmMain.bCimaClick(Sender: TObject);
begin
  lst.MoveSelectedUp;
end;

procedure TfmMain.bBaixoClick(Sender: TObject);
begin
  lst.MoveSelectedDown;
end;

procedure TfmMain.bProtecaoClick(Sender: TObject);
begin
  with TfmNomeMusica.Create(Self) do begin
    try
      lbMusica.Caption := Self.lbMusic.Items.Text;
      Top := 0;
      Left := 0;
      Width := Screen.Width;
      Height := Screen.Height;
      ShowModal;
    finally
      Free;
    end;
  end;
end;

procedure TfmMain.FormCreate(Sender: TObject);
begin
  v.Value := sc.Wave.Volume;
  Play.TimeFormat := tfMilliseconds;
end;

procedure TfmMain.VChange(Sender: TObject);
begin
  sc.Wave.Volume := v.Value;
end;

function TfmMain.PegaTempo(Segundos: Integer): String;
var
  iMil, iMin, iSeg: Integer;
  sMil, sMin, sSeg: String;
begin
  try
    iMin := Segundos div 60000;
    iSeg := (Segundos - (iMin * 60000)) div 1000;
    iMil := Segundos - ((iMin * 60000) + (iSeg * 1000));
    sMin := FormatFloat('00', iMin);
    sSeg := FormatFloat('00', iSeg);
    sMil := FormatFloat('000', iMil);
    Result := sMin + ':' + sSeg+ ':' + sMil;
  except
    Result := '00:00:000';
  end;
end;

procedure TfmMain.Excluirarquivododisco1Click(Sender: TObject);
var
  t: PAnsiChar;
  msg: PAnsiChar;
  arq, mus: String;
begin
  if (lst.Items.Count > 0) and (lst.ItemIndex <> -1) then begin
    t := 'Atenção';
    msg := 'Excluir realmente o arquivo selecionado?';
    arq := lst.Items[lst.itemindex];
    if Application.MessageBox(msg, t, MB_OKCANCEL + MB_DEFBUTTON2) = idok then begin
      mus := ChangeFileExt(arq, '');
      mus := ExtractFileName(mus);
      if Pos(AnsiUpperCase(mus),
        AnsiUpperCase(lbMusic.Items.Text)) > 0 then
        Play.Close;
      if DeleteFile(arq) then begin
        lst.Items.Delete(lst.itemindex);
        fArqs.Refresh;
      end;
    end;
  end;
end;

end.
