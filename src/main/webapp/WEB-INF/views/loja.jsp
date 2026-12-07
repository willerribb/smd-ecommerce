<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="raiz" value="${pageContext.request.contextPath}"/>
<c:set var="titulo" value="Loja"/>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <%@ include file="/WEB-INF/views/fragmentos/head.jspf" %>
</head>
<body>

<div class="iuve-container">
    <%@ include file="/WEB-INF/views/fragmentos/barra.jspf" %>

    <main>
        <h1 class="visually-hidden">Produtos</h1>
        <%@ include file="/WEB-INF/views/fragmentos/mensagens.jspf" %>

        <c:choose>
            <c:when test="${empty vitrine}">
                <div class="vazio">
                    <p class="vazio-titulo">Sentimos<br>muito <span aria-hidden="true">:(</span></p>
                    <p class="vazio-texto">Nenhum produto disponível no momento.<br>Tente novamente mais tarde.</p>
                </div>
            </c:when>
            <c:otherwise>
                <c:forEach var="secao" items="${vitrine}">
                    <c:set var="quantidade" value="${fn:length(secao.value)}"/>
                    <section class="painel mb-4" aria-labelledby="categoria${secao.key.id}">
                        <div class="d-flex flex-wrap justify-content-between align-items-end gap-2 mb-4">
                            <div>
                                <h2 id="categoria${secao.key.id}" class="painel-titulo"><c:out value="${secao.key.nome}"/></h2>
                                <p class="texto-apoio mb-0">${quantidade} ${quantidade == 1 ? 'produto' : 'produtos'}</p>
                            </div>
                            <a href="${raiz}/loja?categoria=${secao.key.id}">Ver tudo<span class="visually-hidden"> de <c:out value="${secao.key.nome}"/></span></a>
                        </div>
                        <ul class="grade-produtos">
                            <c:forEach var="produto" items="${secao.value}" end="5">
                                <%@ include file="/WEB-INF/views/fragmentos/card-produto.jspf" %>
                            </c:forEach>
                        </ul>
                    </section>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </main>
</div>

<%@ include file="/WEB-INF/views/fragmentos/carrinho-lateral.jspf" %>
<%@ include file="/WEB-INF/views/fragmentos/scripts.jspf" %>
</body>
</html>
