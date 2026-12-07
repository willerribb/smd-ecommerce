package ufc.filtro;

import ufc.util.CookieCarrinho;

import javax.servlet.DispatcherType;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import java.io.IOException;

/**
 * Filtro que carrega o carrinho para as páginas.
 */
@WebFilter(urlPatterns = "/WEB-INF/views/*", dispatcherTypes = DispatcherType.FORWARD)
public class CarrinhoFilter implements Filter {

    @Override
    public void init(FilterConfig config) throws ServletException {
    }

    @Override
    public void doFilter(ServletRequest req, ServletResponse resp, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        if (request.getAttribute("carrinho") == null) {
            request.setAttribute("carrinho", CookieCarrinho.carregar(request));
        }
        chain.doFilter(req, resp);
    }

    @Override
    public void destroy() {
    }
}
