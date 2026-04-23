unit Unit1;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls;

const
   TelaMax  = 20;
   MinhocaMax = TelaMax*TelaMax;

type

  TShapeHelper = class(TShape)
  private
    FState : Boolean;
    procedure SetState(State : Boolean);
    function GetState():Boolean;
  public
    X, Y : Integer;
    property State : Boolean read GetState write SetState;
  end;

  TForm1 = class(TForm)
    Panel1: TPanel;
    Timer1: TTimer;
    Panel2: TPanel;
    procedure FormCreate(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    { Private declarations }
    Comida : TPoint;
    Minhoca : Array [1..MinhocaMax] of TPoint;
    Tela : Array [1..TelaMax] of Array [1..TelaMax] of Boolean;
    Led : Array [1..TelaMax] of Array [1..TelaMax] of TShapeHelper;
    MinhocaTamanho : Integer;
    MinhocaDirecao : Word;
    Morte : Boolean;
    procedure TelaClear();
    procedure MinhocaCriar();
    procedure MinhocaAndar();
    procedure ComidaCriar();
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

{ TShapeHelper }

function TShapeHelper.GetState: Boolean;
begin
    Result := FState;
end;

procedure TShapeHelper.SetState(State: Boolean);
begin
    FState := State;
    if State then
       Brush.Color := clRed
    else
       Brush.Color := clGray;
end;

procedure TForm1.TelaClear();
var
    X, Y : Integer;
begin
    for Y := 1 to TelaMax do
    begin
        for X := 1 to TelaMax do
        begin
            Led[X][Y].Brush.Color := clGray;
        end;
    end;
end;

procedure TForm1.MinhocaCriar();
var
    c : Integer;
begin
    //Limpa a minhoca
    for c := 1 to MinhocaMax do
    begin
        Minhoca[c].X := 0;
        Minhoca[c].Y := 0;
    end;

    //Cria a minhoca no centro da tela
    Minhoca[1].X := TelaMax div 2;
    Minhoca[1].Y := Minhoca[1].X;

    //inicia as variaveis
    MinhocaTamanho := 1;
    MinhocaDirecao := 0;
    Panel2.Caption := '0 Pontos.';
    ComidaCriar();
end;

procedure TForm1.MinhocaAndar();
var
    C : Integer;
begin

    //Andar com o corpo
    C := MinhocaTamanho;
    while (C > 1) do
    begin
        Minhoca[C].X := Minhoca[C-1].X;
        Minhoca[C].Y := Minhoca[C-1].Y;
        Dec(C);
    end;

    //Muda a direção da cabeça
    case MinhocaDirecao of
         VK_RIGHT :
         begin
              if (Minhoca[1].X < TelaMax) then
              begin
                  inc(Minhoca[1].X);
              end else
                  Minhoca[1].X := 1;
         end;

         VK_LEFT :
         begin
              if (Minhoca[1].X > 1) then
              begin
                  Dec(Minhoca[1].X);
              end else
                  Minhoca[1].X := TelaMax;
         end;

         VK_UP :
         begin
              if (Minhoca[1].Y > 1) then
              begin
                  Dec(Minhoca[1].Y);
              end else
                  Minhoca[1].Y := TelaMax;
         end;

         VK_DOWN :
         begin
              if (Minhoca[1].Y < TelaMax) then
              begin
                  inc(Minhoca[1].Y);
              end else
                  Minhoca[1].Y := 1;
         end;
    end;

    //verificar se cabeça esta sobre corpo "morte"
    if MinhocaTamanho > 2 then
    begin
        C := 2;
        while (C < MinhocaTamanho+1) and (Morte = False) do
        begin
            Morte := (Minhoca[1].X = Minhoca[C].X) and (Minhoca[1].Y = Minhoca[C].Y);
            inc(C);
        end;
    end;

    //verificar se cabeça esta na Comida
    if (Minhoca[1].X = Comida.X) and (Minhoca[1].Y = Comida.Y) then
    begin
        ComidaCriar();
        Panel2.Caption := MinhocaTamanho.ToString + ' Pontos.';
        if MinhocaTamanho < MinhocaMax then
           inc(MinhocaTamanho);
    end;

end;

procedure TForm1.ComidaCriar();
var
    C : Integer;
    Erro : Boolean;
begin
    //cria comida
    Randomize;
    Comida.X := Random(TelaMax-1)+1;
    Comida.Y := Random(TelaMax-1)+1;

    //verifica se comida esta sobre minhoca
    C := 1;
    Erro := False;
    while (C < MinhocaTamanho+1) and (Erro = False) do
    begin
        Erro := (Comida.X = Minhoca[C].X) and (Comida.Y = Minhoca[C].Y);
        inc(C);
    end;

    //se comida estiver sobre minhoca re cria comida.
    if Erro then
       ComidaCriar();
end;

procedure TForm1.FormCreate(Sender: TObject);
var
    X, Y : Integer;
    Shape : TShapeHelper;
begin
    MinhocaCriar();
    for Y := 1 to TelaMax do
    begin
        for X := 1 to TelaMax do
        begin
            Shape := TShapeHelper.Create(nil);
            Shape.Parent := Panel1;
            Shape.X := X;
            Shape.Y := Y;
            Shape.Width := 15;
            Shape.Height := 15;
            Shape.Shape := stCircle;
            Shape.State := False;
            Shape.Pen.Style := psClear;
            Shape.Left := X*16+20;
            Shape.Top :=  Y*16+20;
            Shape.Visible := True;
            Shape.Brush.Color := clGray;
            Led[X][Y] := Shape;
        end;
    end;

    Timer1.Enabled := True;
end;

procedure TForm1.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
    if Key in [VK_RIGHT,VK_LEFT,VK_UP,VK_DOWN] then
    begin
       MinhocaDirecao := Key;
    end;
end;

procedure TForm1.Timer1Timer(Sender: TObject);
var
    X, Y : Integer;
begin
    if Morte = False then
    begin
        TelaClear();
        MinhocaAndar();

        //insere cabeça minhoca na tela
        Led[Minhoca[1].X][Minhoca[1].Y].Brush.Color := clYellow;

        //insere corpo minhoca na tela
        for Y := 2 to MinhocaTamanho do
        begin
            if( Minhoca[Y].X <> 0) and (Minhoca[Y].Y <> 0) then
               Led[Minhoca[Y].X][Minhoca[Y].Y].Brush.Color := clRed;
        end;

        //insere comida na tela
        Led[Comida.X][Comida.Y].Brush.Color := clLime;
    end;
end;

end.
