<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="raiz" value="${pageContext.request.contextPath}"/>
<c:set var="titulo" value="Pedido feito"/>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <%@ include file="/WEB-INF/views/fragmentos/head.jspf" %>
</head>
<body>

<div class="iuve-container">
    <%@ include file="/WEB-INF/views/fragmentos/barra.jspf" %>

    <main class="d-flex flex-wrap align-items-center gap-5 pt-5">
        <div class="flex-grow-1">
            <h1 class="vazio-titulo">Pedido<br>feito <span aria-hidden="true">:)</span></h1>
            <p class="vazio-texto">Seu pedido nº ${pedido.id} foi registrado.<br>Você acompanha tudo em Meus pedidos.</p>
            <div class="d-flex flex-wrap gap-2 mt-4">
                <a href="${raiz}/minha-conta/pedidos" class="btn btn-escuro btn-lg px-4">Ver meus pedidos</a>
                <a href="${raiz}/loja" class="btn btn-contorno btn-lg px-4">Voltar para a loja</a>
            </div>
        </div>

        <section class="painel flex-grow-1 resumo-pedido" aria-labelledby="tituloResumo">
            <div class="linha-total mb-3">
                <h2 id="tituloResumo" class="h3 mb-0">Pedido nº ${pedido.id}</h2>
                <span class="texto-apoio">${pedido.data}, ${pedido.hora}</span>
            </div>
            <ul class="list-unstyled d-flex flex-column gap-2 mb-3">
                <c:forEach var="item" items="${pedido.itens}">
                    <li class="linha-total">
                        <span>${item.quantidade} × <c:out value="${item.produto.descricao}"/></span>
                        <span class="text-nowrap"><fmt:formatNumber value="${item.subtotal}" type="currency"/></span>
                    </li>
                </c:forEach>
            </ul>
            <div class="linha-total border-top pt-3 mb-3">
                <span class="fs-5 fw-semibold">Total</span>
                <strong class="valor-total"><fmt:formatNumber value="${pedido.total}" type="currency"/></strong>
            </div>
            <p class="texto-apoio mb-0">
                Entrega para <c:out value="${pedido.usuario.nome}"/><br>
                <c:out value="${pedido.usuario.enderecoPartes.logradouro}"/><br>
                <c:out value="${pedido.usuario.enderecoPartes.cidadeUfCep}"/>
            </p>
        </section>
    </main>
</div>

<%@ include file="/WEB-INF/views/fragmentos/carrinho-lateral.jspf" %>
<%@ include file="/WEB-INF/views/fragmentos/scripts.jspf" %>
</body>
</html>
