<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="raiz" value="${pageContext.request.contextPath}"/>
<c:set var="titulo" value="Editar perfil"/>
<c:set var="menuConta" value="perfil"/>
<c:set var="usuario" value="${sessionScope.usuarioLogado}"/>
<c:set var="editandoDados" value="${secao == 'dados'}"/>
<c:set var="erroNoLogin" value="${editandoDados and campoErro == 'login'}"/>
<c:set var="erroNoEmail" value="${editandoDados and campoErro == 'email'}"/>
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
                <section class="painel mb-4" aria-labelledby="tituloPerfil">
                    <h2 id="tituloPerfil" class="painel-titulo mb-4">Editar perfil</h2>
                    <c:if test="${editandoDados and empty campoErro}">
                        <div class="alert alert-danger" role="alert"><c:out value="${erro}"/></div>
                    </c:if>
                    <form action="${raiz}/minha-conta/dados" method="post" class="needs-validation formulario-conta" novalidate>
                        <div class="mb-3">
                            <label for="nome" class="form-label">Nome completo</label>
                            <div class="campo-icone">
                                <i class="ph ph-user" aria-hidden="true"></i>
                                <input type="text" class="form-control" id="nome" name="nome"
                                       value="<c:out value='${editandoDados ? param.nome : usuario.nome}'/>"
                                       maxlength="150" autocomplete="name" required>
                                <div class="invalid-feedback">Informe seu nome.</div>
                            </div>
                        </div>
                        <div class="mb-3">
                            <label for="email" class="form-label">E-mail</label>
                            <div class="campo-icone">
                                <i class="ph ph-envelope-simple" aria-hidden="true"></i>
                                <input type="email" class="form-control ${erroNoEmail ? 'is-invalid' : ''}" id="email" name="email"
                                       value="<c:out value='${editandoDados ? param.email : usuario.email}'/>"
                                       maxlength="150" autocomplete="email" required
                                       ${erroNoEmail ? 'aria-invalid="true" data-erro-servidor autofocus' : ''}>
                                <div class="invalid-feedback" data-mensagem-padrao="Informe um e-mail válido.">
                                    <c:out value="${erroNoEmail ? erro : 'Informe um e-mail válido.'}"/>
                                </div>
                            </div>
                        </div>
                        <div class="mb-4">
                            <label for="login" class="form-label">Nome de usuário</label>
                            <div class="campo-icone">
                                <i class="ph ph-identification-card" aria-hidden="true"></i>
                                <input type="text" class="form-control ${erroNoLogin ? 'is-invalid' : ''}" id="login" name="login"
                                       value="<c:out value='${editandoDados ? param.login : usuario.login}'/>"
                                       minlength="6" maxlength="50" pattern="[A-Za-z0-9._\-]{6,50}" aria-describedby="ajudaLogin"
                                       autocomplete="username" autocapitalize="none" spellcheck="false" required
                                       ${erroNoLogin ? 'aria-invalid="true" data-erro-servidor autofocus' : ''}>
                                <div class="invalid-feedback" data-mensagem-padrao="Use de 6 a 50 caracteres, entre letras, números, ponto, hífen ou sublinhado.">
                                    <c:out value="${erroNoLogin ? erro : 'Use de 6 a 50 caracteres, entre letras, números, ponto, hífen ou sublinhado.'}"/>
                                </div>
                            </div>
                            <div id="ajudaLogin" class="form-text">De 6 a 50 caracteres, sem espaços ou acentos. Pode ter ponto, hífen e sublinhado.</div>
                        </div>
                        <button type="submit" class="btn btn-escuro btn-lg px-4">Salvar alterações</button>
                    </form>
                </section>

                <section class="painel" aria-labelledby="tituloExcluir">
                    <h2 id="tituloExcluir" class="h3">Excluir conta</h2>
                    <c:if test="${secao == 'excluir'}">
                        <div class="alert alert-danger" role="alert"><c:out value="${erro}"/></div>
                    </c:if>
                    <c:choose>
                        <c:when test="${not empty avisoUltimoAdmin}">
                            <p class="mb-0 formulario-conta"><c:out value="${avisoUltimoAdmin}"/></p>
                        </c:when>
                        <c:otherwise>
                            <p class="formulario-conta">
                                Ao excluir sua conta, você perde o acesso a ela.
                            </p>
                            <button type="button" class="btn btn-outline-danger btn-lg px-4"
                                    data-bs-toggle="modal" data-bs-target="#modalExcluir">
                                Excluir minha conta
                            </button>
                        </c:otherwise>
                    </c:choose>
                </section>
            </div>
        </div>
    </main>
</div>

<c:if test="${empty avisoUltimoAdmin}">
<div class="modal fade" id="modalExcluir" tabindex="-1" aria-labelledby="tituloModalExcluir" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <form class="modal-content needs-validation" action="${raiz}/minha-conta/excluir" method="post" novalidate>
            <div class="modal-header">
                <h2 class="modal-title h3" id="tituloModalExcluir">Excluir sua conta?</h2>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Fechar"></button>
            </div>
            <div class="modal-body">
                <p>Essa ação não pode ser desfeita. Para confirmar, digite sua senha.</p>
                <label for="senhaExclusao" class="form-label">Senha</label>
                <div class="campo-icone campo-senha">
                    <i class="ph ph-lock" aria-hidden="true"></i>
                    <input type="password" class="form-control" id="senhaExclusao" name="senha"
                           autocomplete="current-password" required>
                    <c:set var="campoSenha" value="senhaExclusao"/>
                    <%@ include file="/WEB-INF/views/fragmentos/botao-senha.jspf" %>
                    <div class="invalid-feedback">Digite sua senha para confirmar.</div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-contorno btn-lg" data-bs-dismiss="modal">Cancelar</button>
                <button type="submit" class="btn btn-danger btn-lg">Excluir conta</button>
            </div>
        </form>
    </div>
</div>
</c:if>

<%@ include file="/WEB-INF/views/fragmentos/carrinho-lateral.jspf" %>
<%@ include file="/WEB-INF/views/fragmentos/scripts.jspf" %>
</body>
</html>
