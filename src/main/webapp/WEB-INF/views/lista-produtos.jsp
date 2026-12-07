<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="raiz" value="${pageContext.request.contextPath}"/>
<c:choose>
    <c:when test="${not empty categoria}">
        <c:set var="titulo" value="${categoria.nome}"/>
    </c:when>
    <c:otherwise>
        <c:set var="titulo" value="Resultados para “${busca}”"/>
    </c:otherwise>
</c:choose>
<c:set var="quantidade" value="${fn:length(produtos)}"/>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <%@ include file="/WEB-INF/views/fragmentos/head.jspf" %>
</head>
<body>

<div class="iuve-container">
    <%@ include file="/WEB-INF/views/fragmentos/barra.jspf" %>

    <main>
        <a href="${raiz}/loja" class="link-voltar"><i class="ph ph-arrow-left" aria-hidden="true"></i>Voltar para a loja</a>
        <%@ include file="/WEB-INF/views/fragmentos/mensagens.jspf" %>
        <section class="painel mt-2" aria-labelledby="tituloLista">
            <h1 id="tituloLista" class="painel-titulo"><c:out value="${titulo}"/></h1>
            <p class="painel-subtitulo">${quantidade} ${quantidade == 1 ? 'produto' : 'produtos'}</p>
            <c:choose>
                <c:when test="${quantidade == 0}">
                    <p class="mb-0">Nenhum produto encontrado.</p>
                </c:when>
                <c:otherwise>
                    <ul class="grade-produtos">
                        <c:forEach var="produto" items="${produtos}">
                            <%@ include file="/WEB-INF/views/fragmentos/card-produto.jspf" %>
                        </c:forEach>
                    </ul>
                </c:otherwise>
            </c:choose>
        </section>
    </main>
</div>

<%@ include file="/WEB-INF/views/fragmentos/carrinho-lateral.jspf" %>
<%@ include file="/WEB-INF/views/fragmentos/scripts.jspf" %>
</body>
</html>
