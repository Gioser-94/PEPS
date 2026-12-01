FROM httpd:2.4-alpine
COPY apache/demo.apache.conf /usr/local/apache2/conf/demo.apache.conf
RUN echo "Include /usr/local/apache2/conf/demo.apache.conf" >> /usr/local/apache2/conf/httpd.conf
COPY miweb/ /var/www/html/
