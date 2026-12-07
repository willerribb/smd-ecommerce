<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="raiz" value="${pageContext.request.contextPath}"/>
<c:set var="titulo" value="Meus pedidos"/>
<c:set var="menuConta" value="pedidos"/>
<c:set var="quantidade" value="${fn:length(pedidos)}"/>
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
                <section class="painel" aria-labelledby="tituloPedidos">
                    <h2 id="tituloPedidos" class="painel-titulo">Meus pedidos</h2>
                    <p class="painel-subtitulo">${quantidade} ${quantidade == 1 ? 'pedido' : 'pedidos'}</p>
                    <c:choose>
                        <c:when test="${quantidade == 0}">
                            <p>Você ainda não fez nenhum pedido.</p>
                            <a href="${raiz}/loja" class="btn btn-escuro btn-lg px-4">Ver produtos</a>
                        </c:when>
                        <c:otherwise>
                            <ul class="lista-pedidos">
                                <c:forEach var="pedido" items="${pedidos}">
                                    <li>
                                        <a href="${raiz}/minha-conta/pedidos?id=${pedido.id}" class="pedido-link">
                                            <span class="pedido-resumo">
                                                <c:set var="pedidoSituacao" value="${pedido}"/>
                                                <%@ include file="/WEB-INF/views/fragmentos/situacao.jspf" %>
                                                <span class="pedido-numero">Pedido nº ${pedido.id}</span>
                                                <span class="texto-apoio">
                                                    Feito em ${pedido.data} · ${pedido.quantidadeItens} ${pedido.quantidadeItens == 1 ? 'item' : 'itens'}
                                                    · Total <fmt:formatNumber value="${pedido.total}" type="currency"/>
                                                </span>
                                            </span>
                                            <span class="pedido-fotos" aria-hidden="true">
                                                <c:forEach var="item" items="${pedido.itens}" end="2">
                                                    <c:set var="produtoMiniatura" value="${item.produto}"/>
                                                    <c:set var="classeMiniatura" value="miniatura-media"/>
                                                    <%@ include file="/WEB-INF/views/fragmentos/miniatura.jspf" %>
                                                </c:forEach>
                                            </span>
                                            <i class="ph ph-caret-right fs-5" aria-hidden="true"></i>
                                        </a>
                                    </li>
                                </c:forEach>
                            </ul>
                        </c:otherwise>
                    </c:choose>
                </section>
            </div>
        </div>
    </main>
</div>

<%@ include file="/WEB-INF/views/fragmentos/carrinho-lateral.jspf" %>
<%@ include file="/WEB-INF/views/fragmentos/scripts.jspf" %>
</body>
</html>
