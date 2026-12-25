FROM node:22-alpine
ENV NODE_ENV=production
WORKDIR /app
COPY gateway.mjs ./gateway.mjs
EXPOSE 11435
USER node
CMD ["node", "gateway.mjs"]
