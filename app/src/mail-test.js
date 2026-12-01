import nodemailer from 'nodemailer';

var transport = nodemailer.createTransport({
  host: "sandbox.smtp.mailtrap.io",
  port: 2525,
  auth: {
    user: "bf5fd8242fee69",
    pass: "6e68e9a020754f"
  }
});

transport.sendMail({
  from: "Private Person <from@example.com>",
  to: "A Test User <to@example.com>",
  subject: "Hello from Mailtrap",
  text: "This is a test e-mail message."
}, (error, info) => {   
  if (error) {
    return console.log(error);
  }
  console.log("Message sent: %s", info.messageId);
});