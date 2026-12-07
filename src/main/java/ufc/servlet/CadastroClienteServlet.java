package ufc.servlet;

import ufc.dao.UsuarioDAO;
import ufc.modelo.Usuario;
import ufc.util.Endereco;
import ufc.util.Navegacao;
import ufc.util.Sessao;
import ufc.util.ValidadorUsuario;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

/**
 * Servlet do cadastro de clientes.
 */
@WebServlet("/cadastro")
public class CadastroClienteServlet extends HttpServlet {

    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (Sessao.getUsuarioLogado(request) != null) {
            response.sendRedirect(request.getContextPath() + "/loja");
            return;
        }

        Map<String, String> valores = new HashMap<>();
        String destino = request.getParameter("destino");
        if (destino != null) {
            valores.put("destino", Navegacao.destinoSeguro(request, destino));
        }
        Sessao.abrirPainel(request, "cadastro", null, null, valores);
        response.sendRedirect(request.getContextPath() + "/");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String login = ValidadorUsuario.limpar(request.getParameter("login"));
        String senha = request.getParameter("senha");
        String confirmacao = request.getParameter("confirmacaoSenha");
        String nome = ValidadorUsuario.limpar(request.getParameter("nome"));
        String email = ValidadorUsuario.normalizarEmail(request.getParameter("email"));
        Endereco endereco = new Endereco(
                ValidadorUsuario.limpar(request.getParameter("endereco")),
                ValidadorUsuario.limpar(request.getParameter("cidade")),
                ValidadorUsuario.limpar(request.getParameter("estado")),
                Endereco.formatarCep(ValidadorUsuario.limpar(request.getParameter("cep"))));
        String destino = Navegacao.destinoSeguro(request, request.getParameter("destino"));

        String etapa = "1";
        String erro = ValidadorUsuario.validarLogin(login);
        if (erro == null) {
            erro = ValidadorUsuario.validarNovaSenha(senha, confirmacao);
        }
        if (erro == null && usuarioDAO.existeLogin(login)) {
            erro = "Esse nome de usuário já está em uso. Escolha outro.";
        }
        if (erro == null) {
            etapa = "2";
            erro = Endereco.validar(endereco.getLogradouro(), endereco.getCidade(), endereco.getUf(), endereco.getCep());
        }
        if (erro == null) {
            erro = ValidadorUsuario.validarDados(nome, login, email, endereco.juntar());
        }
        if (erro == null && usuarioDAO.existeEmail(email)) {
            erro = "Já existe uma conta com esse e-mail. Se for sua, entre com seu nome de usuário.";
        }

        Usuario novoCliente = new Usuario(nome, login, senha, email, endereco.juntar(), false);

        if (erro == null && !usuarioDAO.insert(novoCliente)) {
            erro = "Não foi possível concluir o cadastro agora. Tente novamente em alguns minutos.";
        }

        if (erro != null) {
            Map<String, String> valores = new HashMap<>();
            valores.put("login", login);
            valores.put("nome", nome);
            valores.put("email", email);
            valores.put("cep", endereco.getCep());
            valores.put("endereco", endereco.getLogradouro());
            valores.put("estado", endereco.getUf());
            valores.put("cidade", endereco.getCidade());
            valores.put("destino", destino);
            valores.put("etapa", etapa);
            Sessao.abrirPainel(request, "cadastro", "danger", erro, valores);
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }

        Sessao.iniciar(request, novoCliente);
        response.sendRedirect(destino);
    }
}
