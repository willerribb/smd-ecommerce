package ufc.servlet;

import ufc.dao.ProdutoDAO;
import ufc.modelo.ItemVenda;
import ufc.modelo.Produto;
import ufc.util.CookieCarrinho;
import ufc.util.Navegacao;
import ufc.util.Numeros;
import ufc.util.Sessao;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * Servlet do carrinho de compras.
 */
@WebServlet("/carrinho")
public class CarrinhoServlet extends HttpServlet {

    private final ProdutoDAO produtoDAO = new ProdutoDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/views/carrinho.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String acao = request.getParameter("acao");
        int id = Numeros.lerInteiro(request.getParameter("id"));
        String destino = Navegacao.destinoSeguro(request, request.getParameter("destino"));

        Map<Integer, Integer> quantidades = new LinkedHashMap<>();
        for (ItemVenda item : CookieCarrinho.carregar(request).getItens()) {
            quantidades.put(item.getProduto().getId(), item.getQuantidade());
        }
        int atual = quantidades.getOrDefault(id, 0);

        if ("remover".equals(acao)) {
            quantidades.remove(id);
        } else if ("diminuir".equals(acao)) {
            if (atual > 1) {
                quantidades.put(id, atual - 1);
            } else {
                quantidades.remove(id);
            }
        } else if ("adicionar".equals(acao) || "aumentar".equals(acao)) {
            String aviso = avisoAoAumentar(id, atual);
            if (aviso == null) {
                quantidades.put(id, atual + 1);
            } else {
                Sessao.definirMensagem(request, "warning", aviso);
            }
        }

        CookieCarrinho.gravar(request, response, quantidades);
        response.sendRedirect(destino);
    }

    private String avisoAoAumentar(int id, int atual) {
        Produto produto = produtoDAO.findById(id);
        if (produto == null || !produto.isAtivo()) {
            return "Esse produto não está mais disponível.";
        }
        if (produto.getQuantidade() == 0) {
            return "\"" + produto.getDescricao() + "\" está sem estoque no momento.";
        }
        if (atual + 1 > produto.getQuantidade()) {
            return produto.getQuantidade() == 1
                    ? "Só temos 1 unidade de \"" + produto.getDescricao() + "\" em estoque."
                    : "Só temos " + produto.getQuantidade() + " unidades de \"" + produto.getDescricao() + "\" em estoque.";
        }
        return null;
    }
}
