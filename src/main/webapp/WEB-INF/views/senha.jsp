<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="raiz" value="${pageContext.request.contextPath}"/>
<c:set var="titulo" value="Mudar senha"/>
<c:set var="menuConta" value="senha"/>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <%@ include file="/WEB-INF/views/fragmentos/head.jspf" %>
</head>
<body>

<div class="iuve-container">
    <%@ include file="/WEB-INF/views/fragmentos/barra.jspf" %>

    <main>
        <h1 class="titulo-pagina">Configurações da conta</h1>
        <div class="conta">
            <%@ include file="/WEB-INF/views/fragmentos/menu-conta.jspf" %>
            <div class="conta-conteudo">
                <%@ include file="/WEB-INF/views/fragmentos/mensagens.jspf" %>
                <section class="painel" aria-labelledby="tituloSenha">
                    <h2 id="tituloSenha" class="painel-titulo mb-4">Mudar senha</h2>
                    <c:if test="${not empty erro}">
                        <div class="alert alert-danger" role="alert"><c:out value="${erro}"/></div>
                    </c:if>
                    <form action="${raiz}/minha-conta/senha" method="post" class="needs-validation formulario-conta" novalidate>
                        <div class="mb-3">
                            <label for="senhaAtual" class="form-label">Senha atual</label>
                            <div class="campo-icone campo-senha">
                                <i class="ph ph-lock" aria-hidden="true"></i>
                                <input type="password" class="form-control" id="senhaAtual" name="senhaAtual"
                                       placeholder="Digite a sua senha" autocomplete="current-password" required>
                                <c:set var="campoSenha" value="senhaAtual"/>
                                <%@ include file="/WEB-INF/views/fragmentos/botao-senha.jspf" %>
                                <div class="invalid-feedback">Informe sua senha atual.</div>
                            </div>
                        </div>
                        <div class="mb-3">
                            <label for="novaSenha" class="form-label">Nova senha</label>
                            <div class="campo-icone campo-senha">
                                <i class="ph ph-lock" aria-hidden="true"></i>
                                <input type="password" class="form-control" id="novaSenha" name="novaSenha"
                                       placeholder="Crie uma senha forte" minlength="6" maxlength="72"
                                       autocomplete="new-password" aria-describedby="ajudaNovaSenha" required>
                                <c:set var="campoSenha" value="novaSenha"/>
                                <%@ include file="/WEB-INF/views/fragmentos/botao-senha.jspf" %>
                                <div class="invalid-feedback">Use pelo menos 6 caracteres.</div>
                            </div>
                            <div id="ajudaNovaSenha" class="form-text">Use pelo menos 6 caracteres.</div>
                        </div>
                        <div class="mb-4">
                            <label for="confirmacaoSenha" class="form-label">Confirme a nova senha</label>
                            <div class="campo-icone">
                                <i class="ph ph-lock" aria-hidden="true"></i>
                                <input type="password" class="form-control" id="confirmacaoSenha" name="confirmacaoSenha"
                                       placeholder="Digite a mesma senha nova" data-confirma="novaSenha"
                                       autocomplete="new-password" required>
                                <div class="invalid-feedback">As senhas não são iguais.</div>
                            </div>
                        </div>
                        <button type="submit" class="btn btn-escuro btn-lg px-4">Alterar senha</button>
                    </form>
                </section>
            </div>
        </div>
    </main>
</div>

<%@ include file="/WEB-INF/views/fragmentos/carrinho-lateral.jspf" %>
<%@ include file="/WEB-INF/views/fragmentos/scripts.jspf" %>
</body>
</html>
