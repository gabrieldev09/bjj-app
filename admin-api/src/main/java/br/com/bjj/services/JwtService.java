package br.com.bjj.services;

import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.SignatureAlgorithm;
import io.jsonwebtoken.security.Keys;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.stereotype.Component;

import java.time.Duration;
import java.util.Date;

@Component
@RequiredArgsConstructor
public class JwtService {

    @Value("${security.jwt.secret}")      private String secret;
    @Value("${security.jwt.expiration}")  private Duration expiration;

    public String gerarToken(UserDetails user) {
        Date agora   = new Date();
        Date expira  = new Date(agora.getTime() + expiration.toMillis());
        return Jwts.builder()
                .setSubject(user.getUsername())
                .setIssuedAt(agora)
                .setExpiration(expira)
                .signWith(Keys.hmacShaKeyFor(secret.getBytes()), SignatureAlgorithm.HS256)
                .compact();
    }

    public String pegarUsername(String token) {
        return Jwts.parser()
                .setSigningKey(secret.getBytes())
                .build()
                .parseClaimsJws(token)
                .getBody()
                .getSubject();
    }
}