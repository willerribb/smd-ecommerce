<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="raiz" value="${pageContext.request.contextPath}"/>
<c:set var="titulo" value="Pedido nº ${pedido.id}"/>
<c:set var="menuConta" value="admpedidos"/>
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
                    <a href="${raiz}/admin/pedidos" class="link-voltar"><i class="ph ph-arrow-left" aria-hidden="true"></i>Pedidos</a>
                    <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
                        <div>
                            <div class="d-flex flex-wrap align-items-baseline gap-3">
                                <h2 id="tituloPedido" class="painel-titulo">Pedido nº ${pedido.id}</h2>
                                <c:set var="pedidoSituacao" value="${pedido}"/>
                                <%@ include file="/WEB-INF/views/fragmentos/situacao.jspf" %>
                            </div>
                            <p class="texto-apoio mb-0">Feito em ${pedido.data}, às ${pedido.hora}</p>
                            <c:if test="${pedido.cancelada}">
                                <p class="mb-0 mt-1">Cancelado em ${pedido.dataCancelamento}. Motivo: <c:out value="${pedido.motivoCancelamento.descricao}"/>.</p>
                            </c:if>
                        </div>
                        <c:if test="${not pedido.cancelada}">
                            <button type="button" class="btn btn-outline-danger btn-lg px-4" data-bs-toggle="modal" data-bs-target="#modalCancelar">
                                Cancelar pedido
                            </button>
                        </c:if>
                    </div>
                    <section class="caixa mb-3" aria-labelledby="tituloCliente">
                        <h3 id="tituloCliente" class="h5">Cliente</h3>
                        <div class="row g-2">
                            <div class="col-md-6">
                                <div class="fw-semibold"><c:out value="${pedido.usuario.nome}"/></div>
                                <div class="texto-apoio"><c:out value="${pedido.usuario.login}"/></div>
                                <div class="texto-apoio text-break"><c:out value="${pedido.usuario.email}"/></div>
                            </div>
                            <div class="col-md-6 texto-apoio">
                                <c:out value="${pedido.usuario.enderecoPartes.logradouro}"/><br>
                                <c:out value="${pedido.usuario.enderecoPartes.cidadeUfCep}"/>
                            </div>
                        </div>
                    </section>
                    <%@ include file="/WEB-INF/views/fragmentos/itens-pedido.jspf" %>
                </section>
            </div>
        </div>
    </main>
</div>

<c:if test="${not pedido.cancelada}">
<div class="modal fade" id="modalCancelar" tabindex="-1" aria-labelledby="tituloModalCancelar" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <form class="modal-content needs-validation" action="${raiz}/admin/pedidos" method="post" novalidate>
            <input type="hidden" name="acao" value="cancelar">
            <input type="hidden" name="id" value="${pedido.id}">
            <div class="modal-header">
                <h2 class="modal-title h3" id="tituloModalCancelar">Cancelar o pedido nº ${pedido.id}?</h2>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Fechar"></button>
            </div>
            <div class="modal-body">
                <label for="motivo" class="form-label">Motivo</label>
                <select class="form-select" id="motivo" name="motivo" required>
                    <option value="" selected>Escolha um motivo</option>
                    <c:forEach var="motivo" items="${motivos}">
                        <option value="${motivo.nome}">
                            <c:out value="${motivo.descricao}"/>${motivo.devolveEstoque ? ' (volta ao estoque)' : ''}
                        </option>
                    </c:forEach>
                </select>
                <div class="invalid-feedback">Escolha um motivo.</div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-contorno btn-lg" data-bs-dismiss="modal">Voltar</button>
                <button type="submit" class="btn btn-danger btn-lg">Cancelar pedido</button>
            </div>
        </form>
    </div>
</div>
</c:if>

<%@ include file="/WEB-INF/views/fragmentos/carrinho-lateral.jspf" %>
<%@ include file="/WEB-INF/views/fragmentos/scripts.jspf" %>
</body>
</html>
