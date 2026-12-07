package ufc.servlet;

import ufc.dao.EstoqueInsuficienteException;
import ufc.dao.ProdutoDAO;
import ufc.dao.VendaDAO;
import ufc.modelo.ItemVenda;
import ufc.modelo.Produto;
import ufc.modelo.Usuario;
import ufc.util.CookieCarrinho;
import ufc.util.Sessao;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * Servlet da finalização da compra.
 */
@WebServlet("/carrinho/finalizar")
public class FinalizarCompraServlet extends HttpServlet {

    private final VendaDAO vendaDAO = new VendaDAO();
    private final ProdutoDAO produtoDAO = new ProdutoDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/carrinho");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String carrinho = request.getContextPath() + "/carrinho";

        Usuario logado = Sessao.getUsuarioLogado(request);
        if (logado == null) {
            Map<String, String> valores = new HashMap<>();
            valores.put("destino", carrinho);
            Sessao.abrirPainel(request, "login", "warning", "Entre na sua conta para finalizar a compra.", valores);
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }

        Map<Integer, Integer> quantidades = new LinkedHashMap<>();
        for (ItemVenda item : CookieCarrinho.carregar(request).getItens()) {
            quantidades.put(item.getProduto().getId(), item.getQuantidade());
        }
        if (quantidades.isEmpty()) {
            response.sendRedirect(carrinho);
            return;
        }

        int vendaId;
        try {
            vendaId = vendaDAO.finalizar(logado.getId(), quantidades);
        } catch (EstoqueInsuficienteException e) {
            Sessao.definirMensagem(request, "danger", "Não foi possível finalizar a compra. "
                    + motivoSemEstoque(e.getProdutoId()));
            response.sendRedirect(carrinho);
            return;
        }

        if (vendaId == 0) {
            Sessao.definirMensagem(request, "danger",
                    "Não foi possível finalizar a compra agora. Tente novamente em alguns minutos.");
            response.sendRedirect(carrinho);
            return;
        }

        CookieCarrinho.esvaziar(request, response);
        response.sendRedirect(request.getContextPath() + "/minha-conta/pedidos?id=" + vendaId + "&novo");
    }

    private String motivoSemEstoque(int produtoId) {
        Produto produto = produtoDAO.findById(produtoId);
        if (produto == null || !produto.isAtivo()) {
            return "Um dos produtos saiu da loja. Atualize o carrinho e tente de novo.";
        }
        String nome = "\"" + produto.getDescricao() + "\"";
        if (produto.getQuantidade() == 0) {
            return nome + " esgotou. Remova-o do carrinho para continuar.";
        }
        if (produto.getQuantidade() == 1) {
            return "Resta só 1 unidade de " + nome + ". Ajuste a quantidade e tente de novo.";
        }
        return "Restam só " + produto.getQuantidade() + " unidades de " + nome + ". Ajuste a quantidade e tente de novo.";
    }
}
