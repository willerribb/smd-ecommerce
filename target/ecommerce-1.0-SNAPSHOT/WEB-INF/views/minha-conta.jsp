<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="raiz" value="${pageContext.request.contextPath}"/>
<c:set var="titulo" value="Minha conta"/>
<c:set var="menuConta" value="visao"/>
<c:set var="usuario" value="${sessionScope.usuarioLogado}"/>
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
                <section class="painel" aria-labelledby="tituloVisao">
                    <div class="d-flex flex-wrap justify-content-between align-items-start gap-3 mb-4">
                        <div>
                            <h2 id="tituloVisao" class="painel-titulo text-uppercase"><c:out value="${usuario.nome}"/></h2>
                            <p class="mb-0"><c:out value="${usuario.email}"/></p>
                        </div>
                        <a href="${raiz}/minha-conta/dados" class="btn btn-primary rounded-pill px-3"><i class="ph ph-pencil-simple" aria-hidden="true"></i>Editar perfil</a>
                    </div>
                    <div class="row g-3">
                        <div class="col-xl-6">
                            <section class="caixa caixa-destaque h-100" aria-labelledby="tituloUltimos">
                                <h3 id="tituloUltimos" class="h4 mb-3">Últimos pedidos</h3>
                                <c:choose>
                                    <c:when test="${empty ultimoPedido}">
                                        <p class="texto-apoio mb-0">Você ainda não fez nenhum pedido.</p>
                                        <a href="${raiz}/loja" class="d-inline-block mt-3 small">Ver produtos</a>
                                    </c:when>
                                    <c:otherwise>
                                        <a href="${raiz}/minha-conta/pedidos?id=${ultimoPedido.id}" class="pedido-link pedido-link-cinza">
                                            <span class="pedido-resumo">
                                                <c:set var="pedidoSituacao" value="${ultimoPedido}"/>
                                                <%@ include file="/WEB-INF/views/fragmentos/situacao.jspf" %>
                                                <span>Nº do pedido: ${ultimoPedido.id}</span>
                                                <span class="texto-apoio">Feito em ${ultimoPedido.data} · Total <fmt:formatNumber value="${ultimoPedido.total}" type="currency"/></span>
                                            </span>
                                            <i class="ph ph-caret-right fs-5" aria-hidden="true"></i>
                                        </a>
                                        <a href="${raiz}/minha-conta/pedidos" class="d-inline-block mt-3 small">Ver todos os pedidos</a>
                                    </c:otherwise>
                                </c:choose>
                            </section>
                        </div>
                        <div class="col-xl-6">
                            <section class="caixa caixa-destaque h-100" aria-labelledby="tituloEndereco">
                                <h3 id="tituloEndereco" class="h4 mb-3">Endereço</h3>
                                <div class="cartao-cinza">
                                    <div class="fw-semibold mb-1"><c:out value="${usuario.nome}"/></div>
                                    <div class="texto-apoio text-uppercase">
                                        <c:out value="${usuario.enderecoPartes.logradouro}"/><br>
                                        <c:out value="${usuario.enderecoPartes.cidadeUfCep}"/>
                                    </div>
                                </div>
                                <a href="${raiz}/minha-conta/endereco" class="d-inline-block mt-3 small">Alterar endereço</a>
                            </section>
                        </div>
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
