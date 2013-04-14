unit NomeMusica;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, JvExControls, JvComponent, JvSpecialProgress, JvScrollText,
  ExtCtrls, StdCtrls;

type
  TfmNomeMusica = class(TForm)
    pb: TJvSpecialProgress;
    Timer1: TTimer;
    lbMusica: TLabel;
    procedure Timer1Timer(Sender: TObject);
    procedure FormClick(Sender: TObject);
    procedure lbMusicaClick(Sender: TObject);
    procedure pbClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  fmNomeMusica: TfmNomeMusica;

implementation

uses Main, MPlayer;

{$R *.dfm}

procedure TfmNomeMusica.Timer1Timer(Sender: TObject);
var
  LV, LH, Cor: Integer;
begin
  Randomize;
  LV := Random(800);
  Randomize;
  LH := Random(800);
  Randomize;
  Cor := Random(65000);
  with fmMain do begin
    if (Play.Mode = mpPlaying) then begin
      if Self.pb.Position > Play.TrackLength[0] then
        Self.pb.Position := 0;
      Self.pb.Maximum := Play.Length;
      Self.pb.Position := Play.Position;
    end;
    if Play.Mode = mpStopped then
      Self.lbMusica.Caption := '* * * P L A Y   M U S I C * * *';
  end;
  lbMusica.Left := lbMusica.Left - 10;
  if lbMusica.Left < -lbMusica.Width then
    lbMusica.Left := Width;
  Canvas.Pen.Color := Cor;
  Canvas.LineTo(LV, LH);
end;

procedure TfmNomeMusica.FormClick(Sender: TObject);
begin
  Close;
end;

procedure TfmNomeMusica.lbMusicaClick(Sender: TObject);
begin
  FormClick(Sender);
end;

procedure TfmNomeMusica.pbClick(Sender: TObject);
begin
  FormClick(Sender);
end;

end.
