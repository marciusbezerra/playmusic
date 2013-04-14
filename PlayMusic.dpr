program PlayMusic;

{%ToDo 'PlayMusic.todo'}

uses
  Forms,
  Main in 'Main.pas' {fmMain},
  NomeMusica in 'NomeMusica.pas' {fmNomeMusica};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TfmMain, fmMain);
  Application.Run;
end.
