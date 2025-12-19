package br.com.bjj.security;


import br.com.bjj.models.Usuario;
import br.com.bjj.repositories.UsuarioRepository;
import br.com.bjj.services.usuarios.RegistrarNovoUsuarioService;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.auth.FirebaseAuthException;
import com.google.firebase.auth.FirebaseToken;

import lombok.AllArgsConstructor;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.authentication.WebAuthenticationDetailsSource;
import org.springframework.web.filter.OncePerRequestFilter;

import javax.servlet.FilterChain;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

import java.sql.Timestamp;
import java.util.*;
import java.util.logging.Level;
import java.util.logging.Logger;
import org.springframework.http.HttpStatus;

@AllArgsConstructor
public class TokenFilter extends OncePerRequestFilter {


    private final SecurityUtils securityUtils;

    private final ObjectMapper objectMapper;

    private final UsuarioRepository usuarioRepository;

    private final RegistrarNovoUsuarioService registrarNovoUsuarioService;

    private static final Logger LOG = Logger.getLogger(TokenFilter.class.getName());

    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) throws ServletException {
        String path = request.getServletPath();          // ex.: /imagens/foto.jpg
        return path.startsWith("/imagens/")              //   ▲  aqui liberamos tudo
                || path.equals("/actuator/health")
                || path.contains("/api/politica_privacidade/view");
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {

        long startTime = System.currentTimeMillis();

        if (request.getRequestURL().toString().endsWith("/actuator/health")) {
            filterChain.doFilter(request, response);
            return;
        }

        if (request.getRequestURL().toString().contains("/api/politica_privacidade/view")) {
            filterChain.doFilter(request, response);
            return;
        }
        
                
        String idToken = securityUtils.getTokenFromRequest(request);        

        if (idToken == null) {
            _send403(response);
            return;
        }

        FirebaseToken decodedToken = null;

        try {
            decodedToken = FirebaseAuth.getInstance().verifyIdToken(idToken);              
        } catch (FirebaseAuthException e) {
            LOG.log(Level.WARNING, "Firebase Exception '{'{0}'}'", e.getLocalizedMessage());
            _send403(response);
            return;
        }

        final Optional<Usuario> resultadoConsulta = usuarioRepository.findById(decodedToken.getUid());

        Usuario usuario;

        if (resultadoConsulta.isEmpty()) {

            if (request.getRequestURL().toString().endsWith("/usuarios/registrar")) {
                _registrarUsuario(startTime, request, response, decodedToken.getUid());
            } else {
                _send403(response);
            }
            return;

        } else {
            usuario = resultadoConsulta.get();

            if (request.getRequestURL().toString().endsWith("/usuarios/registrar")) {
                long totalTime = System.currentTimeMillis() - startTime;

                String appVersion = request.getHeader("X-App-Version");

                if (appVersion == null) {
                    appVersion = "Unknown";
                }

                LOG.log(Level.INFO, "{0} @v{1} ({2}) {3} => {4} in {5} ms", new Object[]{usuario.getId(), appVersion, request.getMethod(), request.getRequestURL(), 200, totalTime});
                response.setStatus(HttpStatus.OK.value());
                return;
            }
        }

        UsuarioAutenticado customPrincipal = new UsuarioAutenticado();
        customPrincipal.setUid(decodedToken.getUid());

        long totalTime = System.currentTimeMillis() - startTime;
        String appVersion = request.getHeader("X-App-Version");

        if (appVersion == null) {
            appVersion = "Unknown";
        }

        LOG.log(Level.INFO, "{0} @v{1} ({2}) {3} => {4} in {5} ms", new Object[]{usuario.getId(), appVersion, request.getMethod(), request.getRequestURL(), 200, totalTime});


        UsernamePasswordAuthenticationToken authentication = new UsernamePasswordAuthenticationToken(
                customPrincipal, decodedToken, null);
        authentication.setDetails(new WebAuthenticationDetailsSource().buildDetails(request));
        SecurityContextHolder.getContext().setAuthentication(authentication);

        filterChain.doFilter(request, response);
    }

    private void _send403(HttpServletResponse response) throws IOException {
        Map<String, Object> errorObject = new HashMap<>();
        int errorCode = 403;
        errorObject.put("message", "Access Denied");
        errorObject.put("error", HttpStatus.FORBIDDEN);
        errorObject.put("code", errorCode);
        errorObject.put("timestamp", new Timestamp(new Date().getTime()));
        response.setContentType("application/json;charset=UTF-8");
        response.setStatus(errorCode);
        response.getWriter().write(objectMapper.writeValueAsString(errorObject));
    }

    private void _registrarUsuario(long startTime, HttpServletRequest request, HttpServletResponse response, String idFirebase) {
        long totalTime = System.currentTimeMillis() - startTime;

        var usuario = registrarNovoUsuarioService.registrar(new RegistrarNovoUsuarioService.Dados(idFirebase));

        String appVersion = Optional.ofNullable(request.getHeader("X-App-Version"))
                .orElse("Unknown");

        LOG.log(Level.INFO, "{0} @v{1} ({2}) {3} => {4} in {5} ms",
                new Object[]{usuario.getId(), appVersion, request.getMethod(), request.getRequestURL(), 200, totalTime});

        response.setStatus(HttpStatus.OK.value());
    }

    private String getIpAddress(HttpServletRequest request) {
        String forwardedFor = request.getHeader("X-Forwarded-For");

        if (forwardedFor != null && !forwardedFor.isBlank()) {
            String[] ips = forwardedFor.split(",");
            for (String ip : ips) {
                ip = ip.trim();
                if (isValidIp(ip)) {
                    return ip; // Retorna o primeiro IP válido
                }
            }
        }

        // Fallback para `request.getRemoteAddr()`
        return request.getRemoteAddr();
    }

    private boolean isValidIp(String ip) {
        return ip.matches(
                "^((25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9]?[0-9])\\.){3}" +  // IPv4
                        "(25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9]?[0-9])$" +
                        "|" + // OU
                        "^(?:[A-Fa-f0-9]{1,4}:){7}[A-Fa-f0-9]{1,4}$" +                // IPv6 padrão
                        "|" +
                        "^::1$" +                                                      // IPv6 localhost
                        "|" +
                        "^(?:[A-Fa-f0-9]{1,4}:){1,7}:$"                                // IPv6 encurtado (::)
        );
    }
}
