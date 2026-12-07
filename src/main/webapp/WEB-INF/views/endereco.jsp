<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="raiz" value="${pageContext.request.contextPath}"/>
<c:set var="titulo" value="Meu endereço"/>
<c:set var="menuConta" value="endereco"/>
<c:set var="cepForm" value="${enderecoForm.cep}"/>
<c:set var="logradouroForm" value="${enderecoForm.logradouro}"/>
<c:set var="ufForm" value="${enderecoForm.uf}"/>
<c:set var="cidadeForm" value="${enderecoForm.cidade}"/>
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
                <section class="painel" aria-labelledby="tituloEndereco">
                    <h2 id="tituloEndereco" class="painel-titulo mb-4">Meu endereço</h2>
                    <c:if test="${not empty erro}">
                        <div class="alert alert-danger" role="alert"><c:out value="${erro}"/></div>
                    </c:if>
                    <form action="${raiz}/minha-conta/endereco" method="post" class="needs-validation formulario-conta" novalidate>
                        <%@ include file="/WEB-INF/views/fragmentos/campos-endereco.jspf" %>
                        <button type="submit" class="btn btn-escuro btn-lg px-4">Salvar endereço</button>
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
