package ufc.servlet;

import ufc.dao.VendaDAO;
import ufc.modelo.MotivoCancelamento;
import ufc.modelo.Venda;
import ufc.util.Datas;
import ufc.util.Numeros;
import ufc.util.Sessao;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDate;

/**
 * Servlet dos pedidos de todos os clientes.
 */
@WebServlet("/admin/pedidos")
public class AdminPedidosServlet extends HttpServlet {

    private final VendaDAO vendaDAO = new VendaDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String id = request.getParameter("id");
        if (id != null) {
            Venda pedido = vendaDAO.findById(Numeros.lerInteiro(id));
            if (pedido == null) {
                Sessao.definirMensagem(request, "warning", "Pedido não encontrado.");
                response.sendRedirect(request.getContextPath() + "/admin/pedidos");
                return;
            }
            request.setAttribute("pedido", pedido);
            request.setAttribute("motivos", MotivoCancelamento.values());
            request.getRequestDispatcher("/WEB-INF/views/admin/pedido.jsp").forward(request, response);
            return;
        }

        LocalDate de = Datas.ler(request.getParameter("de"));
        LocalDate ate = Datas.ler(request.getParameter("ate"));
        if (de != null && ate != null && de.isAfter(ate)) {
            request.setAttribute("erro", "A data inicial deve vir antes da final.");
        } else {
            request.setAttribute("pedidos", vendaDAO.listarTodas(de, ate));
        }
        request.getRequestDispatcher("/WEB-INF/views/admin/pedidos.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id = Numeros.lerInteiro(request.getParameter("id"));
        String detalhe = request.getContextPath() + "/admin/pedidos?id=" + id;

        if (!"cancelar".equals(request.getParameter("acao"))) {
            response.sendRedirect(detalhe);
            return;
        }

        MotivoCancelamento motivo = MotivoCancelamento.deNome(request.getParameter("motivo"));
        if (motivo == null) {
            Sessao.definirMensagem(request, "danger", "Escolha o motivo do cancelamento.");
        } else if (vendaDAO.cancelar(id, motivo)) {
            Sessao.definirMensagem(request, "success", motivo.isDevolveEstoque()
                    ? "Pedido nº " + id + " cancelado. Os produtos voltaram para o estoque."
                    : "Pedido nº " + id + " cancelado.");
        } else {
            Sessao.definirMensagem(request, "danger",
                    "Não foi possível cancelar o pedido. Atualize a página e tente novamente.");
        }
        response.sendRedirect(detalhe);
    }
}
