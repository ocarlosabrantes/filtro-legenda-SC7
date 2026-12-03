#INCLUDE "rwmake.ch"
#INCLUDE "PROTHEUS.CH"
#INCLUDE "TBICONN.CH"
#INCLUDE "COLORS.CH"
#DEFINE ENTER CHR(13)+CHR(10)

/*ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±ºPrograma  ³ FILTERSC7  º Autor ³ carlos.abrantesº Data ³  15/05/2026   º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºDesc.     ³ Filtro por Legenda - Pedido de Compra (SC7)                º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºUso       ³ Ponto de Entrada no Menu de Pedido de Compra               º±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß*/

//Filtro por legenda - Pedido de Compra
*------------------------*
User Function zSC7PCFilLeg
*------------------------*
Local _cFilter  := ""
Local _cBmpName := ""
Local _aCores   := {}
Local _aLegend  := {}
Local _aGetSC7  := {}
Local _nPosBmp  := 0

//Carrega as cores e legendas definidas para SC7 Pedido de Compra
_aGetSC7 := u__gBrwLoadPC('SC7')
IF _aGetSC7[1]
    _aCores  := aClone(_aGetSC7[2])
    _aLegend := aClone(_aGetSC7[3])
ENDIF

u_gBrwLegPC(OemToAnsi("Pedido de Compra"), OemToAnsi("Legenda"), @_aLegend, @_cBmpName, OemToAnsi("Duplo Clique para Ativar o Filtro"))

IF (_nPosBmp := aScan(_aCores, {|aBmp| Upper(AllTrim(aBmp[2])) == Upper(AllTrim(_cBmpName))})) > 0
    // _cFilter := _aCores[_nPosBmp][1]
    // _cFilter := "C7_FILIAL = '" + xFilial('SC7') + "' AND (" + _cFilter + ")"
    _cFilter := "C7_FILIAL = '" + xFilial('SC7') + "' "
    _cFilter += " AND (" + _aCores[_nPosBmp][1] + ")"
	//Aplica filtro especifico para emissão
	_zLoadFatDia(@_cFilter,_cBmpName)
EndIF

//Aplica o filtro no Browser
u_gBrwFilPC('SC7', _cFilter)

Return

*--------------------------------------------*
Static Function _zLoadFatDia(_cFilter,_cBmpName)
*--------------------------------------------*
Default _cFilter := ''

Local _aParamBox := {}
Local _aRet      := {}
Local bOk        := {|| .T. }
Local dDataBase  := Date()

aAdd(_aParamBox,{1,"Data Emissão Maior ou Igual À: ",dDataBase,"","","","",50,.T.})

If !Empty(_cBmpName)

    If ParamBox(_aParamBox,"Filtro por Data",@_aRet,bOk,,,,,,,.F.,.F.)

        _cFilter += " AND C7_EMISSAO >= '"+DtoS(MV_PAR01)+"' "
        //_cFilter += " AND C7_EMISSAO >= STOD('"+DtoS(MV_PAR01)+"') "

    EndIf

EndIf

Return

/*ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±ºPrograma  ³ FILTERSC7  º Autor ³ carlos.abrantesº Data ³  15/05/2026   º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºDesc.     ³ Dialog de exibição da legenda com ícones coloridos         º±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß*/

*-------------------------------------------------------------------------------------*
User Function gBrwLegPC(cTitulo, cMensagem, aLegend, _cBmpName, cMsgAction/*, _lPvUsr*/)
*-------------------------------------------------------------------------------------*
Local aListBox
Local nItem
Local nItens
Local oDlg
Local oFont
Local oListBox

BEGIN SEQUENCE

    DEFAULT aLegend   := {}
    nItens := Len(aLegend)

    IF (nItens == 0)
        BREAK
    EndIF

    DEFAULT cTitulo    := "Legenda"
    DEFAULT cMensagem  := ""
    DEFAULT cMsgAction := ""

    aListBox := Array(nItens, 3)
    For nItem := 1 To nItens
        aListBox[nItem][1] := LoadBitmap(GetResources(), aLegend[nItem][1])
        aListBox[nItem][2] := aLegend[nItem][2]
    Next nItem

    DEFINE MSDIALOG oDlg FROM 0,0 TO 345,410 TITLE OemToAnsi(cTitulo) OF GetWndDefault() PIXEL

        DEFINE FONT oFont NAME "Arial" SIZE 0, -13 BOLD

		// _oCheck1 := TCheckBox():New(001,110,'Filtra meus pedidos?',{||_lPvUsr},oDlg,100,210,,,,,,,,.T.,,,)
    	// _oCheck1:bLClicked := { || _lPvUsr := !_lPvUsr }

        @ 03, 05 SAY OemToAnsi(cMensagem) OF oDlg PIXEL SIZE 200, 010 FONT oFont
        @ 11, 05 TO 012, 200 LABEL "" OF oDlg PIXEL

        @ 15, 05 LISTBOX oListBox FIELDS HEADER " ", "Status" SIZE 200, 150 OF oDlg PIXEL

        oListBox:SetArray(aListBox)
        oListBox:bLDblClick := {|| (_cBmpName := aLegend[oListBox:nAt][1], oDlg:End())}
        oListBox:bLine      := {|| {aListBox[oListBox:nAt][1], aListBox[oListBox:nAt][2]}}
        oListBox:cToolTip   := OemToAnsi(cMsgAction)
        oListBox:Refresh()

    ACTIVATE MSDIALOG oDlg CENTERED

END SEQUENCE

Return(NIL)

/*ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±ºPrograma  ³ FILTERSC7  º Autor ³ carlos.abrantesº Data ³  15/05/2026   º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºDesc.     ³ Aplica o filtro selecionado no Browse da SC7               º±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß*/
User Function gBrwFilPC(_zAlias, _cFilter)
*--------------------------------------*
Local oObjBrow
Local lObjBrw := .F.

BEGIN SEQUENCE
    oObjBrow := GetObjBrow()
    lObjBrw:= ( ValType(oObjBrow)=="O" )

	DbSelectArea(_zAlias)
	
    SetMBTopFilter(_zAlias, _cFilter, .T.)

    // Atualiza as informações do browse
    IF lObjBrw
        oObjBrow:ResetLen()
        oObjBrow:Gotop()
        oObjBrow:Refresh()
    EndIF
END SEQUENCE

Return

/*ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±ºPrograma  ³ FILTERSC7  º Autor ³ carlos.abrantes        º Data ³  15/05/2026   º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºDesc.     ³ Definição das cores e legendas para SC7 Pedido de Compra   º±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß*/

*----------------------------*
User Function _gBrwLoadPC(_cAls)
*----------------------------*
Local _aCor  := {}
Local _aLeg  := {}
Local _aRet  := {.F., _aCor, _aLeg}

Default _cAls := ''

IF _cAls == 'SC7'
    _aRet[1] := .T.

    // Verde - Pendente/Normal
    AADD(_aCor,{ ;
    "C7_QUJE = 0 AND C7_QTDACLA = 0 AND UPPER(C7_CONAPRO) <> 'B' AND C7_TIPO = '1' AND (C7_RESIDUO = '' OR C7_RESIDUO IS NULL)", ;
    "BR_VERDE", ;
    "Pendente/Normal" })

    // Amarelo - Parcial
    AADD(_aCor,{ ;
    "C7_QUJE <> 0 AND C7_QUJE < C7_QUANT AND (C7_RESIDUO = '' OR C7_RESIDUO IS NULL) AND C7_TIPO = '1'", ;
    "BR_AMARELO", ;
    "Entrega Parcial" })

    // Vermelho - Entregue
    AADD(_aCor,{ ;
    "C7_QUJE >= C7_QUANT", ;
    "BR_VERMELHO", ;
    "Entregue" })

    // Azul - Bloqueado / Em Aprovação
    AADD(_aCor,{ ;
    "UPPER(C7_CONAPRO) = 'B' AND (C7_RESIDUO = '' OR C7_RESIDUO IS NULL) AND C7_QUJE <= C7_QUANT", ;
    "BR_AZUL", ;
    "Bloqueado/Em Aprovação" })

    // Cinza - Resíduo
    AADD(_aCor,{ ;
    "(C7_RESIDUO <> '' AND C7_RESIDUO IS NOT NULL)", ;
    "BR_CINZA", ;
    "Resíduo" })

    // //___________| LEGENDAS exibidas no dialog |
    
    _aLeg := {{ "BR_VERDE"   , 'Pendente/Normal'        }, ;
        	  { "BR_AMARELO" , 'Entrega Parcial'        }, ;
        	  { "BR_VERMELHO", 'Entregue'               }, ;
        	  { "BR_AZUL"    , 'Bloqueado/Em Aprovacao' }, ;
        	  { "BR_CINZA"   , 'Residuo'                }}
    
    _aRet[2] := _aCor
    _aRet[3] := _aLeg

EndIF

Return(_aRet)
