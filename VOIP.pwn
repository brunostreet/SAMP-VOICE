#define FILTERSCRIPT

#include <a_samp>
#include <sampvoice>
#include <zcmd>
#include <sscanf2>

#define MAX_RADIOS 200
#define COR_VOIP 0x00FA9AAA
#define COR_ERRO 0xFF0000AA
#define DISTANCIA_LOCAL 15.0
#define VOIP_COOLDOWN 500 // tempo em ms

#define DIALOG_RADINHO      3658
#define DIALOG_CRIARFREQ    3659
#define DIALOG_ENTRARFREQ   3660
#define DIALOG_LISTARFREQ   3661
#define DIALOG_CHATFREQ     3662
#define DIALOG_EXCLUIRFREQ  3663

new bool:VOIP[MAX_PLAYERS];
new Text3D:PlayerText3D[MAX_PLAYERS]; 
//new lastVoipTime[MAX_PLAYERS]; // guarda o ltimo uso do VOIP
new FreqSenha[MAX_RADIOS][32]; // senha da frequencia (máx 31 chars)

new SV_GSTREAM:StreamFreq[MAX_RADIOS] = SV_NULL;
new SV_LSTREAM:lstream[MAX_PLAYERS] = { SV_NULL, ... };

new IDStream[MAX_PLAYERS];
new Text:RadVoipInbf[32];

new msg3d[256];

public OnFilterScriptInit() 
{ 
    print("\n--------------------------------------");
    print(" Sistema de VOIP ativado com sucesso. ");
    print(" Criado por Bruno Street. ");
    print("--------------------------------------\n"); 
    return 1; 
}

public OnFilterScriptExit()
{
    print("\n--------------------------------------");
    print(" Sistema de VOIP desativado com sucesso. ");
    print(" Criado por Bruno Street. ");
    print("--------------------------------------\n"); 
    return 1; 
}

public SV_VOID:OnPlayerActivationKeyPress(SV_UINT:playerid, SV_UINT:keyid)
{
    new name[MAX_PLAYER_NAME];
    GetPlayerName(playerid, name, sizeof(name));

    // Remove qualquer texto antigo
    Delete3DTextLabel(PlayerText3D[playerid]);

    if(keyid == 0x42 && IDStream[playerid] > 0) // Tecla B
    {

        SvAttachSpeakerToStream(StreamFreq[IDStream[playerid]], playerid);
        CarregarTextVOIP(playerid);

        // Cria 3DText azul
        format(msg3d, sizeof(msg3d), "Falando(%d)...", IDStream[playerid]);
        PlayerText3D[playerid] = Create3DTextLabel(msg3d, 0x00BFFFEE, 0.0, 0.0, 0.4, 15.0, playerid, true);
        Attach3DTextLabelToPlayer(PlayerText3D[playerid], playerid, 0.0, 0.0, 0.4);

        PlayerPlaySound(playerid, 1130, 0.0, 0.0, 0.0);

        /*for(new p = 0; p < MAX_PLAYERS; p++)
        {
            if(IDStream[p] == IDStream[playerid] && p != playerid && VOIP[p] == true)
            {
                new txt[128];
                format(txt, sizeof txt, "[Radinho %d]: %s esta transmitindo na frequencia...", IDStream[playerid], name);
                SendClientMessage(p, COR_VOIP, txt);
            }
        }*/
    }
    else if(keyid == 0x42 && IDStream[playerid] == 0) // Tecla B
    {
        SvAttachSpeakerToStream(lstream[playerid], playerid);
        CarregarTextVOIP(playerid);

        // Cria 3DText laranja
        PlayerText3D[playerid] = Create3DTextLabel("Falando...", 0x1E90FFEE, 0.0, 0.0, 0.4, 15.0, playerid, true);
        Attach3DTextLabelToPlayer(PlayerText3D[playerid], playerid, 0.0, 0.0, 0.4);

        new Float:x, Float:y, Float:z;
        GetPlayerPos(playerid, x, y, z);

        /*for(new p = 0; p < MAX_PLAYERS; p++)
        {
            if(IsPlayerInRangeOfPoint(p, DISTANCIA_LOCAL, x, y, z) && p != playerid && VOIP[p] == true)
            {
                new txt[128];
                format(txt, sizeof txt, "[Radinho Local]: %s esta falando perto de voce...", name);
                SendClientMessage(p, COR_VOIP, txt);
            }
        }*/
    }
}



public SV_VOID:OnPlayerActivationKeyRelease(SV_UINT:playerid, SV_UINT:keyid)
{
    if(keyid == 0x42 && IDStream[playerid] > 0)
    {
        SvDetachSpeakerFromStream(StreamFreq[IDStream[playerid]], playerid);
        EsconderTextVOIP(playerid);
        PlayerPlaySound(playerid, 1131, 0.0, 0.0, 0.0);
    }
    else if(keyid == 0x42 && IDStream[playerid] == 0)
    {
        SvDetachSpeakerFromStream(lstream[playerid], playerid);
        EsconderTextVOIP(playerid);
    }
    Delete3DTextLabel(PlayerText3D[playerid]);
}

public OnPlayerConnect(playerid)
{
    IDStream[playerid] = 0;
    VOIP[playerid] = false;

    if (SvGetVersion(playerid) == SV_NULL)
    {
        SendClientMessage(playerid, 0xFF00FFAA, "Versao do VOIP esta invalida.");
        VOIP[playerid] = false;
    }

    else if (SvHasMicro(playerid) == SV_FALSE)
    {
        SendClientMessage(playerid, 0xFF00FFAA, "Sem microfone detectado para o uso do VOIP.");
        VOIP[playerid] = false;
    }

    else if ((lstream[playerid] = SvCreateDLStreamAtPlayer(15.0, SV_INFINITY, playerid, 0xFF4040FF, "Local")))
    {
        SendClientMessage(playerid, 0xFF00FFAA, "Conectado com sucesso ao VOIP.");
        SvAddKey(playerid, 0x42);
        VOIP[playerid] = true;
    }

    return true;
}

public OnPlayerDisconnect(playerid, reason)
{   
    
    if (lstream[playerid])
    {
        SvDeleteStream(lstream[playerid]);
        lstream[playerid] = SV_NULL;
        IDStream[playerid] = 0;
    }

    VOIP[playerid] = false;
    return true;
}

public OnGameModeInit()
{
    CriarTextDraw();
    return true;
}

stock CarregarTextVOIP(playerid)
{
    for(new i; i < sizeof(RadVoipInbf); i ++)
        TextDrawShowForPlayer(playerid, RadVoipInbf[i]);
}

stock EsconderTextVOIP(playerid)
{
    for(new i; i < sizeof(RadVoipInbf); i ++)
        TextDrawHideForPlayer(playerid, RadVoipInbf[i]);
}

CMD:voip(playerid)  return ForT:radinho(playerid);
CMD:radinho(playerid)
{
    if(VOIP[playerid] == false)
        return SendClientMessage(playerid, COR_ERRO, "Voce nao tem nosso sistema VOIP instalado corretamente.");

    ShowPlayerDialog(playerid, DIALOG_RADINHO, DIALOG_STYLE_LIST, "Menu Radio", "Criar Frequencia\nEntrar Frequencia\nSair Frequencia\nListar Frequencias\nChat da Frequencia\nExcluir Frequencia {FF0000}(Admins RCON)", "Selecionar", "Cancelar");
    return 1;
}

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if(!response) return true;

    switch(dialogid)
    {
        case DIALOG_RADINHO:
        {
            switch(listitem)
            {
                case 0: // Criar frequencia
                {
                    ShowPlayerDialog(playerid, DIALOG_CRIARFREQ, DIALOG_STYLE_INPUT, "Criar Frequencia",
                        "Digite o ID da frequencia e a senha (opcional)\n\nExemplo: 100 (minhaSenha) ou apenas 100",
                        "Criar", "Voltar");
                }
                case 1: // Entrar em frequencia
                {
                    ShowPlayerDialog(playerid, DIALOG_ENTRARFREQ, DIALOG_STYLE_INPUT, "Entrar em Frequencia",
                        "Digite o ID da frequencia e a senha (se necessario)\nExemplo: 100 ou 101 minhaSenha",
                        "Entrar", "Voltar");
                }
                case 2: // Sair da frequencia
                {
                    if (IDStream[playerid] == 0)
                        SendClientMessage(playerid, COR_ERRO, "[VOIP]: Voce nao esta em nenhuma frequencia.");
                    else
                    {
                        SvDetachListenerFromStream(StreamFreq[IDStream[playerid]], playerid);

                        new msg[64];
                        format(msg, sizeof msg, "[VOIP]: Voce saiu da frequencia %d.", IDStream[playerid]);
                        SendClientMessage(playerid, COR_VOIP, msg);

                        IDStream[playerid] = 0;
                    }
                }
                case 3: // Listar frequencias
                {
                    new listagem[1024], linha[256], count = 0;
                    listagem[0] = EOS;

                    for(new i = 1; i < MAX_RADIOS; i++)
                    {
                        if(StreamFreq[i] != SV_NULL)
                        {
                            for(new p = 0; p < MAX_PLAYERS; p++)
                            {
                                if(!IsPlayerConnected(p)) 
                                    continue;

                                if(VOIP[p] == false) 
                                    continue;

                                if(IDStream[p] == i) 
                                    count++;
                            }
                            format(linha, sizeof linha, "%02d | Conectados [%d]\n", i, count);
                            strcat(listagem, linha);
                        }
                    }

                    if(strlen(listagem) == 0)
                        strcat(listagem, "{FF4040}[VOIP]: Nenhuma frequencia ativa no momento.");

                    ShowPlayerDialog(playerid, DIALOG_LISTARFREQ, DIALOG_STYLE_MSGBOX, "Frequencias | Conectados:", listagem, "Ok", "");
                }
                case 4: // Chat da Frequencia
                {
                    if(IDStream[playerid] > 0)
                    {
                        ShowPlayerDialog(playerid, DIALOG_CHATFREQ, DIALOG_STYLE_INPUT,
                            "Chat da Frequencia",
                            "Digite sua mensagem para enviar aos jogadores desta frequencia:",
                            "Enviar", "Cancelar");
                    }
                    else SendClientMessage(playerid, COR_ERRO, "[VOIP]: Voce nao esta em nenhuma frequencia.");
                }
                case 5: // Excluir Frequencia
                {
                    if(IsPlayerAdmin(playerid))
                    {
                        ShowPlayerDialog(playerid, DIALOG_EXCLUIRFREQ, DIALOG_STYLE_INPUT,
                            "Excluir Frequencia",
                            "Digite o numero da frequencia que deseja excluir:",
                            "Excluir", "Cancelar");
                    }
                    else SendClientMessage(playerid, COR_ERRO, "[VOIP]: Opcao apenas para administradores.");
                }
            }
        }

        case DIALOG_CRIARFREQ:
        {
            new freqid, senha[32];
            if (sscanf(inputtext, "iS()[32]", freqid, senha))
                return SendClientMessage(playerid, COR_ERRO, "[VOIP]: Uso correto: ID [senha/opcional]");

            if (freqid < 1 || freqid >= MAX_RADIOS)
                return SendClientMessage(playerid, COR_ERRO, "[VOIP]: ID de frequencia invalido.");

            if (StreamFreq[freqid] != SV_NULL)
                return SendClientMessage(playerid, COR_ERRO, "[VOIP]: Essa frequencia ja existe.");

            StreamFreq[freqid] = SvCreateGStream(0xEE9A00FF, "Radio");

            if (strlen(senha) > 0)
            {
                format(FreqSenha[freqid], sizeof FreqSenha[], "%s", senha);
                SendClientMessage(playerid, COR_VOIP, "[VOIP]: Frequencia privada criada com sucesso!");
            }
            else
            {
                FreqSenha[freqid][0] = EOS;
                SendClientMessage(playerid, COR_VOIP, "[VOIP]: Frequencia publica criada com sucesso!");
            }
        }

        case DIALOG_ENTRARFREQ:
        {
            new freqid, senha[32];
            if (sscanf(inputtext, "iS()[32]", freqid, senha))
                return SendClientMessage(playerid, COR_ERRO, "[VOIP]: Uso correto: ID [senha/opcional]");

            if (freqid < 1 || freqid >= MAX_RADIOS)
                return SendClientMessage(playerid, COR_ERRO, "[VOIP]: Frequencia invalida.");

            if (StreamFreq[freqid] == SV_NULL)
                return SendClientMessage(playerid, COR_ERRO, "[VOIP]: Essa frequencia ainda nao existe.");

            if (IDStream[playerid] > 0)
            {
                SvDetachListenerFromStream(StreamFreq[IDStream[playerid]], playerid);
                IDStream[playerid] = 0;
            }

            if (strlen(FreqSenha[freqid]) > 0)
            {
                if (!strlen(senha) || strcmp(FreqSenha[freqid], senha, true) != 0)
                    return SendClientMessage(playerid, COR_ERRO, "[VOIP]: Senha incorreta para essa frequencia.");
            }

            SvAttachListenerToStream(StreamFreq[freqid], playerid);
            IDStream[playerid] = freqid;

            new msg[64];
            format(msg, sizeof msg, "[VOIP]: Voce entrou na frequencia %d.", freqid);
            SendClientMessage(playerid, COR_VOIP, msg);
        }
        case DIALOG_CHATFREQ:
        {
            if(!response) return 1;

            if(IDStream[playerid] > 0)
            {
                new msg[256], name[MAX_PLAYER_NAME];
                GetPlayerName(playerid, name, sizeof(name));
                format(msg, sizeof msg, "[Mensagem Frequencia %d] %s: %s", IDStream[playerid], name, inputtext);

                for(new p = 0; p < MAX_PLAYERS; p++)
                {
                    if(IsPlayerConnected(p) && IDStream[p] == IDStream[playerid] && VOIP[p] == true)
                    {
                        SendClientMessage(p, COR_VOIP, msg);
                    }
                }
            }
            else
            {
                SendClientMessage(playerid, COR_ERRO, "[VOIP]: Voce nao esta em nenhuma frequencia.");
            }
            return 1;
        }

        case DIALOG_EXCLUIRFREQ:
        {
            if(!response) return 1;

            new freq = strval(inputtext);
            if(freq > 0 && freq < MAX_RADIOS && StreamFreq[freq] != SV_NULL)
            {
                for(new p = 0; p < MAX_PLAYERS; p++)
                {
                    if(IsPlayerConnected(p) && IDStream[p] == freq)
                    {
                        IDStream[p] = 0;
                        SvDetachListenerFromStream(StreamFreq[freq], p);
                        SendClientMessage(p, COR_ERRO, "[VOIP]: Esta frequencia foi excluida por um administrador.");
                    }
                }

                StreamFreq[freq] = SV_NULL;
                FreqSenha[freq][0] = EOS;
                SendClientMessage(playerid, COR_VOIP, "[VOIP]: Frequencia excluida com sucesso.");
            }
            else
            {
                SendClientMessage(playerid, COR_ERRO, "[VOIP]: Frequencia invalida.");
            }
            return 1;
        }
    }
    return true;
}

stock CriarTextDraw()
{
    RadVoipInbf[0] = TextDrawCreate(445.000000, 264.000000, "ld_dual:health");
    TextDrawFont(RadVoipInbf[0], 4);
    TextDrawLetterSize(RadVoipInbf[0], 0.600000, 2.000000);
    TextDrawTextSize(RadVoipInbf[0], 57.000000, 84.000000);
    TextDrawSetOutline(RadVoipInbf[0], 1);
    TextDrawSetShadow(RadVoipInbf[0], 0);
    TextDrawAlignment(RadVoipInbf[0], 1);
    TextDrawColor(RadVoipInbf[0], 16711935);
    TextDrawBackgroundColor(RadVoipInbf[0], 255);
    TextDrawBoxColor(RadVoipInbf[0], 50);
    TextDrawUseBox(RadVoipInbf[0], 0);
    TextDrawSetProportional(RadVoipInbf[0], 1);
    TextDrawSetSelectable(RadVoipInbf[0], 0);

    RadVoipInbf[1] = TextDrawCreate(436.000000, 247.000000, "HUD:siterocket");
    TextDrawFont(RadVoipInbf[1], 4);
    TextDrawLetterSize(RadVoipInbf[1], 0.600000, 2.000000);
    TextDrawTextSize(RadVoipInbf[1], 67.500000, 106.000000);
    TextDrawSetOutline(RadVoipInbf[1], 1);
    TextDrawSetShadow(RadVoipInbf[1], 0);
    TextDrawAlignment(RadVoipInbf[1], 1);
    TextDrawColor(RadVoipInbf[1], -65281);
    TextDrawBackgroundColor(RadVoipInbf[1], 255);
    TextDrawBoxColor(RadVoipInbf[1], 50);
    TextDrawUseBox(RadVoipInbf[1], 0);
    TextDrawSetProportional(RadVoipInbf[1], 1);
    TextDrawSetSelectable(RadVoipInbf[1], 0);

    RadVoipInbf[2] = TextDrawCreate(511.000000, 361.000000, "HUD:siterocket");
    TextDrawFont(RadVoipInbf[2], 4);
    TextDrawLetterSize(RadVoipInbf[2], 0.600000, 2.000000);
    TextDrawTextSize(RadVoipInbf[2], -64.500000, -117.500000);
    TextDrawSetOutline(RadVoipInbf[2], 1);
    TextDrawSetShadow(RadVoipInbf[2], 0);
    TextDrawAlignment(RadVoipInbf[2], 1);
    TextDrawColor(RadVoipInbf[2], -65281);
    TextDrawBackgroundColor(RadVoipInbf[2], 255);
    TextDrawBoxColor(RadVoipInbf[2], 50);
    TextDrawUseBox(RadVoipInbf[2], 0);
    TextDrawSetProportional(RadVoipInbf[2], 1);
    TextDrawSetSelectable(RadVoipInbf[2], 0);

    RadVoipInbf[3] = TextDrawCreate(451.000000, 304.000000, ",");
    TextDrawFont(RadVoipInbf[3], 0);
    TextDrawLetterSize(RadVoipInbf[3], 0.912499, 0.699998);
    TextDrawTextSize(RadVoipInbf[3], 459.000000, 79.500000);
    TextDrawSetOutline(RadVoipInbf[3], 0);
    TextDrawSetShadow(RadVoipInbf[3], 0);
    TextDrawAlignment(RadVoipInbf[3], 1);
    TextDrawColor(RadVoipInbf[3], -65281);
    TextDrawBackgroundColor(RadVoipInbf[3], 255);
    TextDrawBoxColor(RadVoipInbf[3], -65281);
    TextDrawUseBox(RadVoipInbf[3], 1);
    TextDrawSetProportional(RadVoipInbf[3], 1);
    TextDrawSetSelectable(RadVoipInbf[3], 0);

    RadVoipInbf[4] = TextDrawCreate(451.000000, 299.000000, "1");
    TextDrawFont(RadVoipInbf[4], 2);
    TextDrawLetterSize(RadVoipInbf[4], 0.554166, 1.549999);
    TextDrawTextSize(RadVoipInbf[4], 400.000000, 17.000000);
    TextDrawSetOutline(RadVoipInbf[4], 1);
    TextDrawSetShadow(RadVoipInbf[4], 0);
    TextDrawAlignment(RadVoipInbf[4], 1);
    TextDrawColor(RadVoipInbf[4], -1);
    TextDrawBackgroundColor(RadVoipInbf[4], 255);
    TextDrawBoxColor(RadVoipInbf[4], 50);
    TextDrawUseBox(RadVoipInbf[4], 0);
    TextDrawSetProportional(RadVoipInbf[4], 1);
    TextDrawSetSelectable(RadVoipInbf[4], 0);

    RadVoipInbf[5] = TextDrawCreate(466.000000, 304.000000, ",");
    TextDrawFont(RadVoipInbf[5], 0);
    TextDrawLetterSize(RadVoipInbf[5], 0.974999, 0.699998);
    TextDrawTextSize(RadVoipInbf[5], 475.500000, 79.500000);
    TextDrawSetOutline(RadVoipInbf[5], 0);
    TextDrawSetShadow(RadVoipInbf[5], 0);
    TextDrawAlignment(RadVoipInbf[5], 1);
    TextDrawColor(RadVoipInbf[5], -65281);
    TextDrawBackgroundColor(RadVoipInbf[5], 255);
    TextDrawBoxColor(RadVoipInbf[5], -65281);
    TextDrawUseBox(RadVoipInbf[5], 1);
    TextDrawSetProportional(RadVoipInbf[5], 1);
    TextDrawSetSelectable(RadVoipInbf[5], 0);

    RadVoipInbf[6] = TextDrawCreate(466.000000, 299.000000, "2");
    TextDrawFont(RadVoipInbf[6], 2);
    TextDrawLetterSize(RadVoipInbf[6], 0.375000, 1.549999);
    TextDrawTextSize(RadVoipInbf[6], 400.000000, 17.000000);
    TextDrawSetOutline(RadVoipInbf[6], 1);
    TextDrawSetShadow(RadVoipInbf[6], 0);
    TextDrawAlignment(RadVoipInbf[6], 1);
    TextDrawColor(RadVoipInbf[6], -1);
    TextDrawBackgroundColor(RadVoipInbf[6], 255);
    TextDrawBoxColor(RadVoipInbf[6], 50);
    TextDrawUseBox(RadVoipInbf[6], 0);
    TextDrawSetProportional(RadVoipInbf[6], 1);
    TextDrawSetSelectable(RadVoipInbf[6], 0);

    RadVoipInbf[7] = TextDrawCreate(500.000000, 233.000000, ",");
    TextDrawFont(RadVoipInbf[7], 0);
    TextDrawLetterSize(RadVoipInbf[7], 1.029165, 1.949998);
    TextDrawTextSize(RadVoipInbf[7], 506.500000, 81.500000);
    TextDrawSetOutline(RadVoipInbf[7], 0);
    TextDrawSetShadow(RadVoipInbf[7], 0);
    TextDrawAlignment(RadVoipInbf[7], 1);
    TextDrawColor(RadVoipInbf[7], 255);
    TextDrawBackgroundColor(RadVoipInbf[7], 255);
    TextDrawBoxColor(RadVoipInbf[7], 255);
    TextDrawUseBox(RadVoipInbf[7], 1);
    TextDrawSetProportional(RadVoipInbf[7], 1);
    TextDrawSetSelectable(RadVoipInbf[7], 0);

    RadVoipInbf[8] = TextDrawCreate(439.000000, 256.000000, "ld_chat:dpad_64");
    TextDrawFont(RadVoipInbf[8], 4);
    TextDrawLetterSize(RadVoipInbf[8], 0.600000, 2.000000);
    TextDrawTextSize(RadVoipInbf[8], 67.500000, 106.000000);
    TextDrawSetOutline(RadVoipInbf[8], 1);
    TextDrawSetShadow(RadVoipInbf[8], 0);
    TextDrawAlignment(RadVoipInbf[8], 1);
    TextDrawColor(RadVoipInbf[8], -65281);
    TextDrawBackgroundColor(RadVoipInbf[8], 255);
    TextDrawBoxColor(RadVoipInbf[8], 50);
    TextDrawUseBox(RadVoipInbf[8], 0);
    TextDrawSetProportional(RadVoipInbf[8], 1);
    TextDrawSetSelectable(RadVoipInbf[8], 0);

    RadVoipInbf[9] = TextDrawCreate(441.000000, 252.000000, "ld_chat:dpad_lr");
    TextDrawFont(RadVoipInbf[9], 4);
    TextDrawLetterSize(RadVoipInbf[9], 0.600000, 2.000000);
    TextDrawTextSize(RadVoipInbf[9], 67.500000, 106.000000);
    TextDrawSetOutline(RadVoipInbf[9], 1);
    TextDrawSetShadow(RadVoipInbf[9], 0);
    TextDrawAlignment(RadVoipInbf[9], 1);
    TextDrawColor(RadVoipInbf[9], -65281);
    TextDrawBackgroundColor(RadVoipInbf[9], 255);
    TextDrawBoxColor(RadVoipInbf[9], 50);
    TextDrawUseBox(RadVoipInbf[9], 0);
    TextDrawSetProportional(RadVoipInbf[9], 1);
    TextDrawSetSelectable(RadVoipInbf[9], 0);

    RadVoipInbf[10] = TextDrawCreate(509.000000, 252.000000, "ld_chat:dpad_lr");
    TextDrawFont(RadVoipInbf[10], 4);
    TextDrawLetterSize(RadVoipInbf[10], 0.600000, 2.000000);
    TextDrawTextSize(RadVoipInbf[10], -66.000000, 106.000000);
    TextDrawSetOutline(RadVoipInbf[10], 1);
    TextDrawSetShadow(RadVoipInbf[10], 0);
    TextDrawAlignment(RadVoipInbf[10], 1);
    TextDrawColor(RadVoipInbf[10], -65281);
    TextDrawBackgroundColor(RadVoipInbf[10], 255);
    TextDrawBoxColor(RadVoipInbf[10], 50);
    TextDrawUseBox(RadVoipInbf[10], 0);
    TextDrawSetProportional(RadVoipInbf[10], 1);
    TextDrawSetSelectable(RadVoipInbf[10], 0);

    RadVoipInbf[11] = TextDrawCreate(500.000000, 213.000000, ",");
    TextDrawFont(RadVoipInbf[11], 0);
    TextDrawLetterSize(RadVoipInbf[11], 1.029165, 1.949998);
    TextDrawTextSize(RadVoipInbf[11], 506.500000, 81.500000);
    TextDrawSetOutline(RadVoipInbf[11], 0);
    TextDrawSetShadow(RadVoipInbf[11], 0);
    TextDrawAlignment(RadVoipInbf[11], 1);
    TextDrawColor(RadVoipInbf[11], 255);
    TextDrawBackgroundColor(RadVoipInbf[11], 255);
    TextDrawBoxColor(RadVoipInbf[11], 255);
    TextDrawUseBox(RadVoipInbf[11], 1);
    TextDrawSetProportional(RadVoipInbf[11], 1);
    TextDrawSetSelectable(RadVoipInbf[11], 0);

    RadVoipInbf[12] = TextDrawCreate(448.000000, 333.000000, "RADIO");
    TextDrawFont(RadVoipInbf[12], 2);
    TextDrawLetterSize(RadVoipInbf[12], 0.154166, 1.049999);
    TextDrawTextSize(RadVoipInbf[12], 400.000000, 17.000000);
    TextDrawSetOutline(RadVoipInbf[12], 1);
    TextDrawSetShadow(RadVoipInbf[12], 0);
    TextDrawAlignment(RadVoipInbf[12], 1);
    TextDrawColor(RadVoipInbf[12], -65281);
    TextDrawBackgroundColor(RadVoipInbf[12], 255);
    TextDrawBoxColor(RadVoipInbf[12], 50);
    TextDrawUseBox(RadVoipInbf[12], 0);
    TextDrawSetProportional(RadVoipInbf[12], 1);
    TextDrawSetSelectable(RadVoipInbf[12], 0);

    RadVoipInbf[13] = TextDrawCreate(451.000000, 316.000000, ",");
    TextDrawFont(RadVoipInbf[13], 0);
    TextDrawLetterSize(RadVoipInbf[13], 0.862498, 0.799998);
    TextDrawTextSize(RadVoipInbf[13], 459.000000, 81.500000);
    TextDrawSetOutline(RadVoipInbf[13], 0);
    TextDrawSetShadow(RadVoipInbf[13], 0);
    TextDrawAlignment(RadVoipInbf[13], 1);
    TextDrawColor(RadVoipInbf[13], -65281);
    TextDrawBackgroundColor(RadVoipInbf[13], 255);
    TextDrawBoxColor(RadVoipInbf[13], -65281);
    TextDrawUseBox(RadVoipInbf[13], 1);
    TextDrawSetProportional(RadVoipInbf[13], 1);
    TextDrawSetSelectable(RadVoipInbf[13], 0);

    RadVoipInbf[14] = TextDrawCreate(451.000000, 312.000000, "4");
    TextDrawFont(RadVoipInbf[14], 2);
    TextDrawLetterSize(RadVoipInbf[14], 0.420832, 1.600000);
    TextDrawTextSize(RadVoipInbf[14], 400.000000, 17.000000);
    TextDrawSetOutline(RadVoipInbf[14], 1);
    TextDrawSetShadow(RadVoipInbf[14], 0);
    TextDrawAlignment(RadVoipInbf[14], 1);
    TextDrawColor(RadVoipInbf[14], -1);
    TextDrawBackgroundColor(RadVoipInbf[14], 255);
    TextDrawBoxColor(RadVoipInbf[14], 50);
    TextDrawUseBox(RadVoipInbf[14], 0);
    TextDrawSetProportional(RadVoipInbf[14], 1);
    TextDrawSetSelectable(RadVoipInbf[14], 0);

    RadVoipInbf[15] = TextDrawCreate(483.000000, 304.000000, ",");
    TextDrawFont(RadVoipInbf[15], 0);
    TextDrawLetterSize(RadVoipInbf[15], 0.974999, 0.699998);
    TextDrawTextSize(RadVoipInbf[15], 489.500000, 79.500000);
    TextDrawSetOutline(RadVoipInbf[15], 0);
    TextDrawSetShadow(RadVoipInbf[15], 0);
    TextDrawAlignment(RadVoipInbf[15], 1);
    TextDrawColor(RadVoipInbf[15], -65281);
    TextDrawBackgroundColor(RadVoipInbf[15], 255);
    TextDrawBoxColor(RadVoipInbf[15], -65281);
    TextDrawUseBox(RadVoipInbf[15], 1);
    TextDrawSetProportional(RadVoipInbf[15], 1);
    TextDrawSetSelectable(RadVoipInbf[15], 0);

    RadVoipInbf[16] = TextDrawCreate(482.000000, 299.000000, "3");
    TextDrawFont(RadVoipInbf[16], 2);
    TextDrawLetterSize(RadVoipInbf[16], 0.375000, 1.549999);
    TextDrawTextSize(RadVoipInbf[16], 400.000000, 17.000000);
    TextDrawSetOutline(RadVoipInbf[16], 1);
    TextDrawSetShadow(RadVoipInbf[16], 0);
    TextDrawAlignment(RadVoipInbf[16], 1);
    TextDrawColor(RadVoipInbf[16], -1);
    TextDrawBackgroundColor(RadVoipInbf[16], 255);
    TextDrawBoxColor(RadVoipInbf[16], 50);
    TextDrawUseBox(RadVoipInbf[16], 0);
    TextDrawSetProportional(RadVoipInbf[16], 1);
    TextDrawSetSelectable(RadVoipInbf[16], 0);

    RadVoipInbf[17] = TextDrawCreate(466.000000, 317.000000, ",");
    TextDrawFont(RadVoipInbf[17], 0);
    TextDrawLetterSize(RadVoipInbf[17], 0.974999, 0.699998);
    TextDrawTextSize(RadVoipInbf[17], 475.500000, 79.500000);
    TextDrawSetOutline(RadVoipInbf[17], 0);
    TextDrawSetShadow(RadVoipInbf[17], 0);
    TextDrawAlignment(RadVoipInbf[17], 1);
    TextDrawColor(RadVoipInbf[17], -65281);
    TextDrawBackgroundColor(RadVoipInbf[17], 255);
    TextDrawBoxColor(RadVoipInbf[17], -65281);
    TextDrawUseBox(RadVoipInbf[17], 1);
    TextDrawSetProportional(RadVoipInbf[17], 1);
    TextDrawSetSelectable(RadVoipInbf[17], 0);

    RadVoipInbf[18] = TextDrawCreate(483.000000, 317.000000, ",");
    TextDrawFont(RadVoipInbf[18], 0);
    TextDrawLetterSize(RadVoipInbf[18], 0.974999, 0.699998);
    TextDrawTextSize(RadVoipInbf[18], 489.500000, 79.500000);
    TextDrawSetOutline(RadVoipInbf[18], 0);
    TextDrawSetShadow(RadVoipInbf[18], 0);
    TextDrawAlignment(RadVoipInbf[18], 1);
    TextDrawColor(RadVoipInbf[18], -65281);
    TextDrawBackgroundColor(RadVoipInbf[18], 255);
    TextDrawBoxColor(RadVoipInbf[18], -65281);
    TextDrawUseBox(RadVoipInbf[18], 1);
    TextDrawSetProportional(RadVoipInbf[18], 1);
    TextDrawSetSelectable(RadVoipInbf[18], 0);

    RadVoipInbf[19] = TextDrawCreate(467.000000, 312.000000, "5");
    TextDrawFont(RadVoipInbf[19], 2);
    TextDrawLetterSize(RadVoipInbf[19], 0.354166, 1.500000);
    TextDrawTextSize(RadVoipInbf[19], 400.000000, 17.000000);
    TextDrawSetOutline(RadVoipInbf[19], 1);
    TextDrawSetShadow(RadVoipInbf[19], 0);
    TextDrawAlignment(RadVoipInbf[19], 1);
    TextDrawColor(RadVoipInbf[19], -1);
    TextDrawBackgroundColor(RadVoipInbf[19], 255);
    TextDrawBoxColor(RadVoipInbf[19], 50);
    TextDrawUseBox(RadVoipInbf[19], 0);
    TextDrawSetProportional(RadVoipInbf[19], 1);
    TextDrawSetSelectable(RadVoipInbf[19], 0);

    RadVoipInbf[20] = TextDrawCreate(447.000000, 264.000000, "ld_dual:backgnd");
    TextDrawFont(RadVoipInbf[20], 4);
    TextDrawLetterSize(RadVoipInbf[20], 0.354166, 1.500000);
    TextDrawTextSize(RadVoipInbf[20], 54.000000, 35.500000);
    TextDrawSetOutline(RadVoipInbf[20], 1);
    TextDrawSetShadow(RadVoipInbf[20], 0);
    TextDrawAlignment(RadVoipInbf[20], 1);
    TextDrawColor(RadVoipInbf[20], -1);
    TextDrawBackgroundColor(RadVoipInbf[20], 255);
    TextDrawBoxColor(RadVoipInbf[20], 50);
    TextDrawUseBox(RadVoipInbf[20], 0);
    TextDrawSetProportional(RadVoipInbf[20], 1);
    TextDrawSetSelectable(RadVoipInbf[20], 0);

    RadVoipInbf[21] = TextDrawCreate(482.000000, 312.000000, "6");
    TextDrawFont(RadVoipInbf[21], 2);
    TextDrawLetterSize(RadVoipInbf[21], 0.354166, 1.500000);
    TextDrawTextSize(RadVoipInbf[21], 400.000000, 17.000000);
    TextDrawSetOutline(RadVoipInbf[21], 1);
    TextDrawSetShadow(RadVoipInbf[21], 0);
    TextDrawAlignment(RadVoipInbf[21], 1);
    TextDrawColor(RadVoipInbf[21], -1);
    TextDrawBackgroundColor(RadVoipInbf[21], 255);
    TextDrawBoxColor(RadVoipInbf[21], 50);
    TextDrawUseBox(RadVoipInbf[21], 0);
    TextDrawSetProportional(RadVoipInbf[21], 1);
    TextDrawSetSelectable(RadVoipInbf[21], 0);

    RadVoipInbf[22] = TextDrawCreate(451.000000, 295.000000, ",");
    TextDrawFont(RadVoipInbf[22], 0);
    TextDrawLetterSize(RadVoipInbf[22], 0.908333, -0.150000);
    TextDrawTextSize(RadVoipInbf[22], 460.000000, 81.500000);
    TextDrawSetOutline(RadVoipInbf[22], 0);
    TextDrawSetShadow(RadVoipInbf[22], 0);
    TextDrawAlignment(RadVoipInbf[22], 1);
    TextDrawColor(RadVoipInbf[22], -16776961);
    TextDrawBackgroundColor(RadVoipInbf[22], 255);
    TextDrawBoxColor(RadVoipInbf[22], -16776961);
    TextDrawUseBox(RadVoipInbf[22], 1);
    TextDrawSetProportional(RadVoipInbf[22], 1);
    TextDrawSetSelectable(RadVoipInbf[22], 0);

    RadVoipInbf[23] = TextDrawCreate(469.000000, 295.000000, ",");
    TextDrawFont(RadVoipInbf[23], 0);
    TextDrawLetterSize(RadVoipInbf[23], 0.908333, -0.150000);
    TextDrawTextSize(RadVoipInbf[23], 478.000000, 81.500000);
    TextDrawSetOutline(RadVoipInbf[23], 0);
    TextDrawSetShadow(RadVoipInbf[23], 0);
    TextDrawAlignment(RadVoipInbf[23], 1);
    TextDrawColor(RadVoipInbf[23], 65535);
    TextDrawBackgroundColor(RadVoipInbf[23], 255);
    TextDrawBoxColor(RadVoipInbf[23], 65535);
    TextDrawUseBox(RadVoipInbf[23], 1);
    TextDrawSetProportional(RadVoipInbf[23], 1);
    TextDrawSetSelectable(RadVoipInbf[23], 0);

    RadVoipInbf[24] = TextDrawCreate(489.000000, 295.000000, ",");
    TextDrawFont(RadVoipInbf[24], 0);
    TextDrawLetterSize(RadVoipInbf[24], 0.908333, -0.150000);
    TextDrawTextSize(RadVoipInbf[24], 497.000000, 81.500000);
    TextDrawSetOutline(RadVoipInbf[24], 0);
    TextDrawSetShadow(RadVoipInbf[24], 0);
    TextDrawAlignment(RadVoipInbf[24], 1);
    TextDrawColor(RadVoipInbf[24], 16711935);
    TextDrawBackgroundColor(RadVoipInbf[24], 255);
    TextDrawBoxColor(RadVoipInbf[24], 16711935);
    TextDrawUseBox(RadVoipInbf[24], 1);
    TextDrawSetProportional(RadVoipInbf[24], 1);
    TextDrawSetSelectable(RadVoipInbf[24], 0);

    RadVoipInbf[25] = TextDrawCreate(500.000000, 198.000000, ",");
    TextDrawFont(RadVoipInbf[25], 0);
    TextDrawLetterSize(RadVoipInbf[25], 1.029165, 1.949998);
    TextDrawTextSize(RadVoipInbf[25], 506.500000, 81.500000);
    TextDrawSetOutline(RadVoipInbf[25], 0);
    TextDrawSetShadow(RadVoipInbf[25], 0);
    TextDrawAlignment(RadVoipInbf[25], 1);
    TextDrawColor(RadVoipInbf[25], 255);
    TextDrawBackgroundColor(RadVoipInbf[25], 255);
    TextDrawBoxColor(RadVoipInbf[25], 255);
    TextDrawUseBox(RadVoipInbf[25], 1);
    TextDrawSetProportional(RadVoipInbf[25], 1);
    TextDrawSetSelectable(RadVoipInbf[25], 0);

    RadVoipInbf[26] = TextDrawCreate(500.000000, 208.000000, ",");
    TextDrawFont(RadVoipInbf[26], 0);
    TextDrawLetterSize(RadVoipInbf[26], 1.029165, 0.049998);
    TextDrawTextSize(RadVoipInbf[26], 506.500000, 81.500000);
    TextDrawSetOutline(RadVoipInbf[26], 0);
    TextDrawSetShadow(RadVoipInbf[26], 0);
    TextDrawAlignment(RadVoipInbf[26], 1);
    TextDrawColor(RadVoipInbf[26], -65281);
    TextDrawBackgroundColor(RadVoipInbf[26], 255);
    TextDrawBoxColor(RadVoipInbf[26], -65281);
    TextDrawUseBox(RadVoipInbf[26], 1);
    TextDrawSetProportional(RadVoipInbf[26], 1);
    TextDrawSetSelectable(RadVoipInbf[26], 0);

    RadVoipInbf[27] = TextDrawCreate(500.000000, 220.000000, ",");
    TextDrawFont(RadVoipInbf[27], 0);
    TextDrawLetterSize(RadVoipInbf[27], 1.029165, 0.049998);
    TextDrawTextSize(RadVoipInbf[27], 506.500000, 81.500000);
    TextDrawSetOutline(RadVoipInbf[27], 0);
    TextDrawSetShadow(RadVoipInbf[27], 0);
    TextDrawAlignment(RadVoipInbf[27], 1);
    TextDrawColor(RadVoipInbf[27], -65281);
    TextDrawBackgroundColor(RadVoipInbf[27], 255);
    TextDrawBoxColor(RadVoipInbf[27], -65281);
    TextDrawUseBox(RadVoipInbf[27], 1);
    TextDrawSetProportional(RadVoipInbf[27], 1);
    TextDrawSetSelectable(RadVoipInbf[27], 0);

    RadVoipInbf[28] = TextDrawCreate(500.000000, 233.000000, ",");
    TextDrawFont(RadVoipInbf[28], 0);
    TextDrawLetterSize(RadVoipInbf[28], 1.029165, 0.049998);
    TextDrawTextSize(RadVoipInbf[28], 506.500000, 81.500000);
    TextDrawSetOutline(RadVoipInbf[28], 0);
    TextDrawSetShadow(RadVoipInbf[28], 0);
    TextDrawAlignment(RadVoipInbf[28], 1);
    TextDrawColor(RadVoipInbf[28], -65281);
    TextDrawBackgroundColor(RadVoipInbf[28], 255);
    TextDrawBoxColor(RadVoipInbf[28], -65281);
    TextDrawUseBox(RadVoipInbf[28], 1);
    TextDrawSetProportional(RadVoipInbf[28], 1);
    TextDrawSetSelectable(RadVoipInbf[28], 0);

    RadVoipInbf[29] = TextDrawCreate(470.000000, 333.000000, "BPL");
    TextDrawFont(RadVoipInbf[29], 2);
    TextDrawLetterSize(RadVoipInbf[29], 0.154166, 1.049999);
    TextDrawTextSize(RadVoipInbf[29], 400.000000, 17.000000);
    TextDrawSetOutline(RadVoipInbf[29], 1);
    TextDrawSetShadow(RadVoipInbf[29], 0);
    TextDrawAlignment(RadVoipInbf[29], 1);
    TextDrawColor(RadVoipInbf[29], -65281);
    TextDrawBackgroundColor(RadVoipInbf[29], 255);
    TextDrawBoxColor(RadVoipInbf[29], 50);
    TextDrawUseBox(RadVoipInbf[29], 0);
    TextDrawSetProportional(RadVoipInbf[29], 1);
    TextDrawSetSelectable(RadVoipInbf[29], 0);

    RadVoipInbf[30] = TextDrawCreate(486.000000, 265.000000, "97%");
    TextDrawFont(RadVoipInbf[30], 2);
    TextDrawLetterSize(RadVoipInbf[30], 0.120833, 1.000000);
    TextDrawTextSize(RadVoipInbf[30], 400.000000, 17.000000);
    TextDrawSetOutline(RadVoipInbf[30], 1);
    TextDrawSetShadow(RadVoipInbf[30], 0);
    TextDrawAlignment(RadVoipInbf[30], 1);
    TextDrawColor(RadVoipInbf[30], -1);
    TextDrawBackgroundColor(RadVoipInbf[30], 255);
    TextDrawBoxColor(RadVoipInbf[30], 50);
    TextDrawUseBox(RadVoipInbf[30], 0);
    TextDrawSetProportional(RadVoipInbf[30], 1);
    TextDrawSetSelectable(RadVoipInbf[30], 0);

    RadVoipInbf[31] = TextDrawCreate(483.000000, 327.000000, "ld_beat:circle");
    TextDrawFont(RadVoipInbf[31], 4);
    TextDrawLetterSize(RadVoipInbf[31], 0.154166, 1.049999);
    TextDrawTextSize(RadVoipInbf[31], 16.000000, 15.500000);
    TextDrawSetOutline(RadVoipInbf[31], 1);
    TextDrawSetShadow(RadVoipInbf[31], 0);
    TextDrawAlignment(RadVoipInbf[31], 1);
    TextDrawColor(RadVoipInbf[31], -1);
    TextDrawBackgroundColor(RadVoipInbf[31], 255);
    TextDrawBoxColor(RadVoipInbf[31], 50);
    TextDrawUseBox(RadVoipInbf[31], 0);
    TextDrawSetProportional(RadVoipInbf[31], 1);
    TextDrawSetSelectable(RadVoipInbf[31], 1);
}