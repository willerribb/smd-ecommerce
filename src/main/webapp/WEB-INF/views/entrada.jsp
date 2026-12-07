<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="raiz" value="${pageContext.request.contextPath}"/>
<c:set var="titulo" value="Entrar"/>
<c:set var="painelPedido" value="${sessionScope.painel}"/>
<c:set var="valores" value="${sessionScope.valoresPainel}"/>
<c:set var="abrirCadastro" value="${painelPedido == 'cadastro'}"/>
<c:set var="valoresLogin" value="${painelPedido == 'login' ? valores : null}"/>
<c:set var="valoresCadastro" value="${abrirCadastro ? valores : null}"/>
<c:set var="segundaEtapa" value="${valoresCadastro.etapa == '2'}"/>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <%@ include file="/WEB-INF/views/fragmentos/head.jspf" %>
</head>
<body>

<main class="entrada">
    <div class="entrada-cartao">
        <h1 class="visually-hidden">IUVe</h1>

        <%@ include file="/WEB-INF/views/fragmentos/mensagens.jspf" %>

        <section id="painelLogin" data-painel aria-labelledby="tituloLogin" ${abrirCadastro ? 'hidden' : ''}>
            <h2 id="tituloLogin" class="entrada-titulo entrada-titulo-leve">Que bom<br><span class="destaque">ver você</span> de novo</h2>
            <p class="entrada-subtitulo">Use seu nome de usuário para entrar</p>

            <c:if test="${painelPedido == 'login' and not empty sessionScope.mensagemPainel}">
                <div class="alert alert-${sessionScope.tipoMensagemPainel}" role="alert">
                    <c:out value="${sessionScope.mensagemPainel}"/>
                </div>
            </c:if>

            <form action="${raiz}/login" method="post" class="needs-validation" novalidate>
                <input type="hidden" name="destino" value="<c:out value='${valores.destino}'/>">
                <div class="mb-3">
                    <label for="loginUsername" class="form-label">Nome de usuário</label>
                    <div class="campo-icone">
                        <i class="ph ph-user" aria-hidden="true"></i>
                        <input type="text" class="form-control" id="loginUsername" name="login" placeholder="Digite seu login"
                               value="<c:out value='${valoresLogin.login}'/>"
                               autocomplete="username" autocapitalize="none" spellcheck="false" required>
                        <div class="invalid-feedback">Informe seu nome de usuário.</div>
                    </div>
                </div>
                <div class="mb-4">
                    <label for="loginPassword" class="form-label">Senha</label>
                    <div class="campo-icone campo-senha">
                        <i class="ph ph-lock" aria-hidden="true"></i>
                        <input type="password" class="form-control" id="loginPassword" name="senha" placeholder="Digite a sua senha"
                               autocomplete="current-password" required>
                        <c:set var="campoSenha" value="loginPassword"/>
                        <%@ include file="/WEB-INF/views/fragmentos/botao-senha.jspf" %>
                        <div class="invalid-feedback">Informe sua senha.</div>
                    </div>
                </div>
                <button type="submit" class="btn btn-escuro btn-lg w-100">Entrar</button>
            </form>

            <p class="entrada-rodape mt-4 mb-0">
                Ainda não tem uma conta?
                <button type="button" class="btn btn-link p-0 align-baseline text-decoration-underline" data-alternar="painelCadastro">Criar conta</button>
            </p>
        </section>

        <section id="painelCadastro" data-painel aria-label="Criar conta" ${abrirCadastro ? '' : 'hidden'}>
            <c:if test="${abrirCadastro and not empty sessionScope.mensagemPainel}">
                <div class="alert alert-${sessionScope.tipoMensagemPainel}" role="alert">
                    <c:out value="${sessionScope.mensagemPainel}"/>
                </div>
            </c:if>

            <form action="${raiz}/cadastro" method="post" class="needs-validation" novalidate data-etapas>
                <input type="hidden" name="destino" value="<c:out value='${valores.destino}'/>">

                <fieldset data-etapa ${segundaEtapa ? 'hidden' : ''}>
                    <h2 class="entrada-titulo">Crie sua conta</h2>
                    <p class="entrada-subtitulo">Leva pouco mais de um minuto</p>

                    <div class="mb-3">
                        <label for="loginSignup" class="form-label">Nome de usuário</label>
                        <div class="campo-icone">
                            <i class="ph ph-user" aria-hidden="true"></i>
                            <input type="text" class="form-control" id="loginSignup" name="login" placeholder="Sem espaços ou acentos"
                                   value="<c:out value='${valoresCadastro.login}'/>"
                                   minlength="6" maxlength="50" pattern="[A-Za-z0-9._\-]{6,50}"
                                   autocomplete="username" autocapitalize="none" spellcheck="false" required>
                            <div class="invalid-feedback">Use de 6 a 50 caracteres, entre letras, números, ponto, hífen ou sublinhado.</div>
                        </div>
                    </div>
                    <div class="mb-3">
                        <label for="passwordSignup" class="form-label">Senha</label>
                        <div class="campo-icone campo-senha">
                            <i class="ph ph-lock" aria-hidden="true"></i>
                            <input type="password" class="form-control" id="passwordSignup" name="senha" placeholder="Crie uma senha forte"
                                   minlength="6" maxlength="72" autocomplete="new-password" aria-describedby="ajudaSenha" required>
                            <c:set var="campoSenha" value="passwordSignup"/>
                            <%@ include file="/WEB-INF/views/fragmentos/botao-senha.jspf" %>
                            <div class="invalid-feedback">A senha requer pelo menos 6 caracteres.</div>
                        </div>
                        <div id="ajudaSenha" class="form-text">Use pelo menos 6 caracteres.</div>
                    </div>
                    <div class="mb-4">
                        <label for="confirmSignup" class="form-label">Confirme sua senha</label>
                        <div class="campo-icone">
                            <i class="ph ph-lock" aria-hidden="true"></i>
                            <input type="password" class="form-control" id="confirmSignup" name="confirmacaoSenha"
                                   placeholder="Digite a mesma senha que você já criou"
                                   data-confirma="passwordSignup" autocomplete="new-password" required>
                            <div class="invalid-feedback">As senhas não são iguais.</div>
                        </div>
                    </div>
                    <button type="button" class="btn btn-escuro btn-lg w-100" data-avancar>Continuar</button>

                    <p class="entrada-rodape mt-4 mb-0">
                        Já tem uma conta?
                        <button type="button" class="btn btn-link p-0 align-baseline text-decoration-underline" data-alternar="painelLogin">Entrar</button>
                    </p>
                </fieldset>

                <fieldset data-etapa ${segundaEtapa ? '' : 'hidden'}>
                    <button type="button" class="btn btn-link link-voltar p-0 fw-normal mb-2" data-voltar>
                        <i class="ph ph-arrow-left" aria-hidden="true"></i>Voltar
                    </button>
                    <h2 class="entrada-titulo">Mais alguns detalhes</h2>
                    <p class="entrada-subtitulo">Queremos te conhecer melhor</p>

                    <div class="mb-3">
                        <label for="name" class="form-label">Nome completo</label>
                        <input type="text" class="form-control" id="name" name="nome" placeholder="Nome e sobrenome"
                               value="<c:out value='${valoresCadastro.nome}'/>"
                               maxlength="150" autocomplete="name" required>
                        <div class="invalid-feedback">Informe seu nome completo.</div>
                    </div>
                    <div class="mb-3">
                        <label for="emailSignup" class="form-label">E-mail</label>
                        <div class="campo-icone">
                            <i class="ph ph-envelope-simple" aria-hidden="true"></i>
                            <input type="email" class="form-control" id="emailSignup" name="email" placeholder="seuemail@exemplo.com"
                                   value="<c:out value='${valoresCadastro.email}'/>"
                                   maxlength="150" autocomplete="email" required>
                            <div class="invalid-feedback">Informe um e-mail válido.</div>
                        </div>
                    </div>

                    <h3 class="entrada-secao">Endereço</h3>
                    <c:set var="cepForm" value="${valoresCadastro.cep}"/>
                    <c:set var="logradouroForm" value="${valoresCadastro.endereco}"/>
                    <c:set var="ufForm" value="${valoresCadastro.estado}"/>
                    <c:set var="cidadeForm" value="${valoresCadastro.cidade}"/>
                    <%@ include file="/WEB-INF/views/fragmentos/campos-endereco.jspf" %>

                    <button type="submit" class="btn btn-escuro btn-lg w-100">Criar conta</button>
                </fieldset>
            </form>
        </section>

        <p class="entrada-rodape mt-4 mb-0">
            <a href="${raiz}/loja" class="link-secondary">Explorar o catálogo sem criar uma conta</a>
        </p>
    </div>
</main>

<%@ include file="/WEB-INF/views/fragmentos/scripts.jspf" %>

<c:remove var="painel" scope="session"/>
<c:remove var="mensagemPainel" scope="session"/>
<c:remove var="tipoMensagemPainel" scope="session"/>
<c:remove var="valoresPainel" scope="session"/>
</body>
</html>
