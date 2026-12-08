<%@ Language="VBScript" CodePage="65001" %>
<% Option Explicit %>
<!--#include file="email-config.asp"-->
<%
Response.Buffer = True
Response.ContentType = "application/json"
Response.Charset = "utf-8"
Response.AddHeader "Cache-Control", "no-store"
Sub Reply(code, message)
  Response.Status = code
  Response.Write "{""ok"":false,""message"":""" & message & """}"
  Response.End
End Sub
If Request.ServerVariables("REQUEST_METHOD") <> "POST" Then
  Response.AddHeader "Allow", "POST"
  Call Reply("405 Method Not Allowed", "Use o formulario de contato.")
End If
If Request.TotalBytes > 30000 Then Call Reply("413 Payload Too Large", "Mensagem muito longa.")
Dim nome, email, telefone, servico, mensagem, rx, origin, host
host = LCase(Request.ServerVariables("HTTP_HOST"))
origin = LCase(Request.ServerVariables("HTTP_ORIGIN"))
If origin <> "" Then
  If origin <> "http://" & host And origin <> "https://" & host Then Call Reply("403 Forbidden", "Origem nao permitida.")
End If
If Trim(Request.Form("website")) <> "" Then Call Reply("400 Bad Request", "Formulario invalido.")
nome = Trim(Request.Form("nome"))
email = Trim(Request.Form("email"))
telefone = Trim(Request.Form("telefone"))
servico = Trim(Request.Form("servico"))
mensagem = Trim(Request.Form("mensagem"))
If Len(nome)<2 Or Len(nome)>100 Or Len(email)>200 Or Len(telefone)>30 Or Len(mensagem)<3 Or Len(mensagem)>5000 Then Call Reply("400 Bad Request", "Revise os campos do formulario.")
Set rx = New RegExp
rx.Pattern = "^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$"
If Not rx.Test(email) Then Call Reply("400 Bad Request", "Informe um e-mail valido.")
If InStr(email, vbCr)>0 Or InStr(email, vbLf)>0 Then Call Reply("400 Bad Request", "E-mail invalido.")
Select Case servico
  Case "Criação de site", "Logotipo", "Sistemas", "Manutenção", "Outro assunto"
  Case Else: Call Reply("400 Bad Request", "Selecione um servico.")
End Select
If SmtpHost="" Or MailSender="" Or MailRecipient="" Then Call Reply("503 Service Unavailable", "O envio direto aguarda configuracao SMTP.")
If IsDate(Session("last_contact")) Then
  If DateDiff("s",Session("last_contact"),Now())<60 Then Call Reply("429 Too Many Requests", "Aguarde um minuto antes de enviar outra mensagem.")
End If
Dim mail, cfg, fields, sendError
On Error Resume Next
Set cfg = Server.CreateObject("CDO.Configuration")
Set fields = cfg.Fields
fields.Item("http://schemas.microsoft.com/cdo/configuration/sendusing") = 2
fields.Item("http://schemas.microsoft.com/cdo/configuration/smtpserver") = SmtpHost
fields.Item("http://schemas.microsoft.com/cdo/configuration/smtpserverport") = SmtpPort
fields.Item("http://schemas.microsoft.com/cdo/configuration/smtpusessl") = SmtpUseSSL
fields.Item("http://schemas.microsoft.com/cdo/configuration/smtpconnectiontimeout") = 15
If SmtpUser<>"" Then
  fields.Item("http://schemas.microsoft.com/cdo/configuration/smtpauthenticate") = 1
  fields.Item("http://schemas.microsoft.com/cdo/configuration/sendusername") = SmtpUser
  fields.Item("http://schemas.microsoft.com/cdo/configuration/sendpassword") = SmtpPassword
End If
fields.Update
Set mail = Server.CreateObject("CDO.Message")
Set mail.Configuration = cfg
mail.From = MailSender
mail.To = MailRecipient
mail.ReplyTo = email
mail.Subject = "Contato pelo site AP Sites"
mail.BodyPart.Charset = "utf-8"
mail.TextBody = "Nome: " & nome & vbCrLf & "E-mail: " & email & vbCrLf & "WhatsApp: " & telefone & vbCrLf & "Servico: " & servico & vbCrLf & vbCrLf & mensagem
Session("last_contact") = Now()
mail.Send
sendError = Err.Number
On Error GoTo 0
Set mail = Nothing
Set cfg = Nothing
If sendError<>0 Then Call Reply("502 Bad Gateway", "Nao foi possivel enviar. Tente pelo WhatsApp ou pelo aplicativo de e-mail.")
Response.Write "{""ok"":true}"
%>
