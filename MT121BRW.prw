#INCLUDE "RWMAKE.CH"
#include "protheus.ch"  
#INCLUDE "FWPrintSetup.ch"    
#DEFINE  ENTER CHR(13)+CHR(10)
	
/*ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±ºPrograma  ³ MT121BRW º Autor ³ 	carlos.abrantes  º Data ³  15/05/2026   º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºDescricao ³ PE- MENU PEDIDO DE COMPRAS                                   ¹±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß*/ 
*---------------------*
User Function MT121BRW
*---------------------* 

//aAdd(aRotina,{'@ Relatorio',"u_SNYCOMR90()" , 0, 2, 0, Nil}) 
aAdd(aRotina,{'@ Relatorio',"u_SNYCR90MAIL()" , 0, 2, 0, Nil})
aAdd(aRotina,{'@ Relatorio Ped.Com.',"u_zRelPedCom()" , 0, 2, 0, Nil})
AAdd(aRotina,{'@ Filtro Pedido de Compra <F8>', 'u_zSC7PCFilLeg()', 0, 1, 0, Nil})
SetKey(VK_F8,{|| u_zSC7PCFilLeg()})

Return
