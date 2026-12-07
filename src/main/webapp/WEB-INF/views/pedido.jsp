<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="raiz" value="${pageContext.request.contextPath}"/>
<c:set var="titulo" value="Pedido nº ${pedido.id}"/>
<c:set var="menuConta" value="pedidos"/>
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
                <section class="painel" aria-labelledby="tituloPedido">
                    <a href="${raiz}/minha-conta/pedidos" class="link-voltar"><i class="ph ph-arrow-left" aria-hidden="true"></i>Meus pedidos</a>
                    <div class="d-flex flex-wrap align-items-baseline gap-3">
                        <h2 id="tituloPedido" class="painel-titulo">Pedido nº ${pedido.id}</h2>
                        <c:set var="pedidoSituacao" value="${pedido}"/>
                        <%@ include file="/WEB-INF/views/fragmentos/situacao.jspf" %>
                    </div>
                    <p class="texto-apoio mb-2">Feito em ${pedido.data}, às ${pedido.hora}</p>
                    <c:if test="${pedido.cancelada}">
                        <p>Cancelado em ${pedido.dataCancelamento}. Motivo: <c:out value="${pedido.motivoCancelamento.descricao}"/>.</p>
                    </c:if>
                    <div class="mt-4">
                        <%@ include file="/WEB-INF/views/fragmentos/itens-pedido.jspf" %>
                    </div>
                </section>
            </div>
        </div>
    </main>
</div>

<%@ include file="/WEB-INF/views/fragmentos/carrinho-lateral.jspf" %>
<%@ include file="/WEB-INF/views/fragmentos/scripts.jspf" %>
</body>
</html>
