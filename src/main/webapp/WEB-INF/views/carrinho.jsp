<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="raiz" value="${pageContext.request.contextPath}"/>
<c:set var="titulo" value="Meu carrinho"/>
<c:set var="logado" value="${sessionScope.usuarioLogado}"/>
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
        <h1 class="titulo-pagina mt-1">Meu carrinho</h1>

        <%@ include file="/WEB-INF/views/fragmentos/mensagens.jspf" %>

        <div data-vivo="carrinho-pagina">
        <c:choose>
            <c:when test="${carrinho.vazio}">
                <div class="vazio">
                    <p class="vazio-titulo">Nada por<br>aqui ainda</p>
                    <p class="vazio-texto">Seu carrinho está vazio.<br>Os produtos que você adicionar aparecem aqui.</p>
                    <a href="${raiz}/loja" class="btn btn-escuro btn-lg mt-3 px-4">Ir às compras</a>
                </div>
            </c:when>
            <c:otherwise>
                <div class="carrinho">
                    <section class="painel carrinho-itens" aria-label="Itens do carrinho">
                        <ul class="carrinho-lista">
                            <c:forEach var="item" items="${carrinho.itens}">
                                <li class="carrinho-item">
                                    <c:set var="produtoMiniatura" value="${item.produto}"/>
                                    <c:set var="classeMiniatura" value="miniatura-grande"/>
                                    <%@ include file="/WEB-INF/views/fragmentos/miniatura.jspf" %>
                                    <div class="carrinho-item-info">
                                        <span class="small texto-apoio"><c:out value="${item.produto.categoria.nome}"/></span>
                                        <span class="fs-5"><c:out value="${item.produto.descricao}"/></span>
                                        <span class="texto-apoio"><fmt:formatNumber value="${item.preco}" type="currency"/> a unidade</span>
                                    </div>
                                    <%@ include file="/WEB-INF/views/fragmentos/quantidade.jspf" %>
                                    <strong class="carrinho-subtotal"><fmt:formatNumber value="${item.subtotal}" type="currency"/></strong>
                                </li>
                            </c:forEach>
                        </ul>
                    </section>

                    <aside class="painel carrinho-resumo" aria-labelledby="tituloResumo">
                        <h2 id="tituloResumo" class="h3 mb-0">Resumo</h2>
                        <div class="linha-total">
                            <span class="texto-apoio">Subtotal (${carrinho.quantidadeTotal} ${carrinho.quantidadeTotal == 1 ? 'item' : 'itens'})</span>
                            <span><fmt:formatNumber value="${carrinho.total}" type="currency"/></span>
                        </div>
                        <div class="linha-total border-top pt-3">
                            <span class="fs-5 fw-semibold">Total</span>
                            <strong class="valor-total"><fmt:formatNumber value="${carrinho.total}" type="currency"/></strong>
                        </div>
                        <c:if test="${not empty logado}">
                            <div class="caixa p-3">
                                <div class="fw-semibold">Entregar para <c:out value="${logado.nome}"/></div>
                                <div class="texto-apoio">
                                    <c:out value="${logado.enderecoPartes.logradouro}"/><br>
                                    <c:out value="${logado.enderecoPartes.cidadeUfCep}"/>
                                </div>
                                <a href="${raiz}/minha-conta/endereco" class="d-inline-block mt-2 small">Alterar endereço</a>
                            </div>
                        </c:if>
                        <div class="d-grid gap-2">
                            <form action="${raiz}/carrinho/finalizar" method="post">
                                <button type="submit" class="btn btn-escuro btn-lg w-100">Finalizar compra</button>
                            </form>
                            <a href="${raiz}/loja" class="btn btn-contorno btn-lg">Continuar comprando</a>
                        </div>
                    </aside>
                </div>
            </c:otherwise>
        </c:choose>
        </div>
    </main>
</div>

<%@ include file="/WEB-INF/views/fragmentos/carrinho-lateral.jspf" %>
<%@ include file="/WEB-INF/views/fragmentos/scripts.jspf" %>
</body>
</html>
