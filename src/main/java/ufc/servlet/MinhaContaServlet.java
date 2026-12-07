package ufc.servlet;

import ufc.dao.VendaDAO;
import ufc.modelo.Usuario;
import ufc.modelo.Venda;
import ufc.util.Sessao;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

/**
 * Servlet da visão geral da conta.
 */
@WebServlet("/minha-conta")
public class MinhaContaServlet extends HttpServlet {

    private final VendaDAO vendaDAO = new VendaDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Usuario logado = Sessao.getUsuarioLogado(request);
        List<Venda> pedidos = vendaDAO.listarDoUsuario(logado.getId());
        if (!pedidos.isEmpty()) {
            request.setAttribute("ultimoPedido", pedidos.get(0));
        }
        request.getRequestDispatcher("/WEB-INF/views/minha-conta.jsp").forward(request, response);
    }
}
