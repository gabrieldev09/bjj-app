package br.com.bjj.security;

import br.com.bjj.repositories.UsuarioRepository;
import br.com.bjj.services.usuarios.RegistrarNovoUsuarioService;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.AllArgsConstructor;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpStatus;
import org.springframework.security.config.annotation.method.configuration.EnableGlobalMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.annotation.web.configuration.WebSecurityConfigurerAdapter;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.AuthenticationEntryPoint;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

import java.sql.Timestamp;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Configuration
@EnableWebSecurity
@EnableGlobalMethodSecurity(securedEnabled = true,
        jsr250Enabled   = true,
        prePostEnabled  = true)
@AllArgsConstructor
public class SecurityConfig extends WebSecurityConfigurerAdapter {

    private final ObjectMapper objectMapper;
    private final SecurityUtils securityUtils;
    private final UsuarioRepository usuarioRepository;
    private final RegistrarNovoUsuarioService registrarNovoUsuarioService;

    @Bean
    public TokenFilter tokenAuthenticationFilter() {
        return new TokenFilter(securityUtils, objectMapper,
                usuarioRepository, registrarNovoUsuarioService);
    }

    @Bean
    public AuthenticationEntryPoint restAuthenticationEntryPoint() {
        return (req, resp, ex) -> {
            Map<String, Object> body = new HashMap<>();
            body.put("message",   "Access Denied");
            body.put("error",     HttpStatus.FORBIDDEN);
            body.put("code",      403);
            body.put("timestamp", new Timestamp(System.currentTimeMillis()));
            resp.setStatus(403);
            resp.setContentType("application/json;charset=UTF-8");
            resp.getWriter().write(objectMapper.writeValueAsString(body));
        };
    }

    @Override
    protected void configure(HttpSecurity http) throws Exception {
        http.cors().and().csrf().disable()

                // Stateless JWT
                .sessionManagement()
                .sessionCreationPolicy(SessionCreationPolicy.STATELESS)
                .and()

                // Tratar erros de autenticação
                .exceptionHandling()
                .authenticationEntryPoint(restAuthenticationEntryPoint())
                .and()

                // Regras de acesso
                .authorizeRequests()
                .antMatchers("/actuator/health",
                        "/imagens/**")           // <-- ACESSO LIVRE
                .permitAll()
                .anyRequest()
                .authenticated()
                .and()

                // Filtro que valida o token antes do UsernamePasswordAuthenticationFilter
                .addFilterBefore(tokenAuthenticationFilter(),
                        UsernamePasswordAuthenticationFilter.class);
    }

    /* Opcional: se você preferir que a cadeia de filtros nem chegue a ser executada
       para /imagens/** (economiza alguns microssegundos), basta descomentar:

    @Override
    public void configure(WebSecurity web) throws Exception {
        web.ignoring().antMatchers("/imagens/**");
    }
    */

    /** CORS global liberando tudo */
    @Bean
    public CorsConfigurationSource corsConfigurationSource() {
        var config = new CorsConfiguration();
        config.setAllowedOriginPatterns(List.of("*"));  // aceita qualquer origem
        config.setAllowedMethods(List.of("GET","POST","PUT","PATCH","DELETE","OPTIONS"));
        config.setAllowedHeaders(List.of("*"));
        config.setExposedHeaders(List.of("Authorization"));
        config.setAllowCredentials(true);

        var source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", config);
        return source;
    }
}