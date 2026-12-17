package com.agstech.rent.config;

import com.agstech.rent.model.Customer;
import com.agstech.rent.model.Employee;
import com.agstech.rent.model.Session;
import com.agstech.rent.repository.CustomerRepository;
import com.agstech.rent.repository.EmployeeRepository;
import com.agstech.rent.service.SessionService;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;
import java.util.Optional;


public class TokenAuthenticationFilter extends OncePerRequestFilter {
    private final SessionService sessionService;
    private final CustomerRepository customerRepository;
    private final EmployeeRepository employeeRepository;

    public TokenAuthenticationFilter(SessionService sessionService, CustomerRepository customerRepository, EmployeeRepository employeeRepository) {
        this.sessionService = sessionService;
        this.customerRepository = customerRepository;
        this.employeeRepository = employeeRepository;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain) throws ServletException, IOException {

// only customerid, no employee roles
//        SessionService.extractTokenFromHeader(request.getHeader("Authorization")) //Optional token von header, wenn da, weiter
//        .flatMap(token -> sessionService.getCustomerIdByToken(token))//Optional customerId von token, wenn da, weiter
//        .flatMap(customerId -> customerRepository.findById(customerId))//Optional customer von customerId, wenn da, weiter
//        .ifPresent(customer -> {
//                    var authentication = new UsernamePasswordAuthenticationToken(customer, null, List.of());
//                    SecurityContextHolder.getContext().setAuthentication(authentication);
//        });

        // Alternative
//        SessionService.extractTokenFromHeader(request.getHeader("Authorization")).ifPresent(token -> {
//
//            Long customerId = sessionService.getCustomerIdByToken(token).orElse(null);
//
//            if (customerId != null) {
//                Customer customer = customerRepository.findById(customerId).orElse(null);
//
//                if (customer != null) {
//                    var authentication = new UsernamePasswordAuthenticationToken(customer, null, List.of());
//                    SecurityContextHolder.getContext().setAuthentication(authentication);
//                }
//
//            }
//        });
//        Alternative, länger, aber leichter zu lesen

// considering employee role also
// Short version:
//        SessionService.extractTokenFromHeader(request.getHeader("Authorization"))
//                .flatMap(token -> sessionService.findValidSessionByToken(token))
//                .ifPresent(this.authenticateSession(session));

// längere Alternative:
        String authHeader = request.getHeader("Authorization");
        Optional<String> tokenOptional = SessionService.extractTokenFromHeader(authHeader);

        if (tokenOptional.isPresent()) {
            Optional<Session> sessionOptional = sessionService.findValidSessionByToken(tokenOptional.get());

            if (sessionOptional.isPresent()) {
                authenticateSession(sessionOptional.get());
            }
        }

      //  SessionService.extractTokenFromHeader(request.getHeader("Authorization")) //Optional token von header, wenn da, weiter
//        .flatMap(token -> sessionService.getCustomerIdByToken(token))//Optional customerId von token, wenn da, weiter
//        .flatMap(customerId -> customerRepository.findById(customerId))//Optional customer von customerId, wenn da, weiter
//        .ifPresent(customer -> {
//                    var authentication = new UsernamePasswordAuthenticationToken(customer, null, List.of());
//                    SecurityContextHolder.getContext().setAuthentication(authentication);
//        });

        filterChain.doFilter(request, response);
    }

    private void authenticateSession(Session session) {
        Session.AccountType accountType = session.getAccountType();

        if (accountType == Session.AccountType.CUSTOMER) {
            Long customerId = session.getCustomerId();

            if (customerId != null) {
                Optional<Customer> customerOptional = customerRepository.findByCustomerId(customerId);

                if (customerOptional.isPresent()) {
                    Customer customer = customerOptional.get();
                    setAuthentication(customer, "ROLE_CUSTOMER");
                }
            }
        } else if (accountType == Session.AccountType.EMPLOYEE) {
            Long employeeId = session.getEmployeeId();

            if (employeeId != null) {
                Optional<Employee> employeeOptional = employeeRepository.findByEmployeeId(employeeId);

                if (employeeOptional.isPresent()) {
                    Employee employee = employeeOptional.get();
                    setAuthentication(employee, "ROLE_EMPLOYEE");
                }
            }
        }
    }

    private void setAuthentication(Object person, String role) {
        var authorities = List.of(new SimpleGrantedAuthority(role));
        var authentication = new UsernamePasswordAuthenticationToken(person, null, authorities);
        SecurityContextHolder.getContext().setAuthentication(authentication);
    }
}
