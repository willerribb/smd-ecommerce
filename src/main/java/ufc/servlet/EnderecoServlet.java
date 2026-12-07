package ufc.servlet;

import ufc.dao.UsuarioDAO;
import ufc.modelo.Usuario;
import ufc.util.Endereco;
import ufc.util.Sessao;
import ufc.util.ValidadorUsuario;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * Servlet da edição do endereço.
 */
@WebServlet("/minha-conta/endereco")
public class EnderecoServlet extends HttpServlet {

    private static final String PAGINA = "/WEB-INF/views/endereco.jsp";

    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Usuario logado = Sessao.getUsuarioLogado(request);
        request.setAttribute("enderecoForm", logado.getEnderecoPartes());
        request.getRequestDispatcher(PAGINA).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        Usuario logado = Sessao.getUsuarioLogado(request);
        Endereco endereco = new Endereco(
                ValidadorUsuario.limpar(request.getParameter("endereco")),
                ValidadorUsuario.limpar(request.getParameter("cidade")),
                ValidadorUsuario.limpar(request.getParameter("estado")),
                Endereco.formatarCep(ValidadorUsuario.limpar(request.getParameter("cep"))));

        String erro = Endereco.validar(endereco.getLogradouro(), endereco.getCidade(),
                endereco.getUf(), endereco.getCep());
        if (erro == null && endereco.juntar().length() > 255) {
            erro = "O endereço está longo demais. Abrevie o logradouro.";
        }

        Usuario atualizado = new Usuario(logado.getId(), logado.getNome(), logado.getLogin(), null,
                logado.getEmail(), endereco.juntar(), logado.isAdmin(), true);

        if (erro == null && !usuarioDAO.update(atualizado)) {
            erro = "Não foi possível salvar agora. Tente novamente em alguns minutos.";
        }
        if (erro != null) {
            request.setAttribute("erro", erro);
            request.setAttribute("enderecoForm", endereco);
            request.getRequestDispatcher(PAGINA).forward(request, response);
            return;
        }

        Sessao.atualizarUsuario(request, atualizado);
        Sessao.definirMensagem(request, "success", "Seu endereço foi atualizado.");
        response.sendRedirect(request.getContextPath() + "/minha-conta/endereco");
    }
}
